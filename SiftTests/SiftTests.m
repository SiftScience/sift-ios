// Copyright (c) 2016 Sift Science. All rights reserved.

@import CoreLocation;
@import XCTest;

#import "SiftUtils.h"

#import "Sift.h"
#import "Sift+Private.h"
#import "SiftIosAppStateCollector.h"
#import "SiftIosAppStateCollector+Private.h"
#import "SiftTokenBucket.h"
#import "SiftUploader.h"
#import "XCTestCase+SiftCollector.h"

// Overrides the getter so no real authorization query (an XPC call) is made.
@interface SiftStubAuthorizationLocationManager : CLLocationManager
@property (nonatomic) CLAuthorizationStatus stubbedStatus;
@end

@implementation SiftStubAuthorizationLocationManager

- (CLAuthorizationStatus)authorizationStatus {
    return self.stubbedStatus;
}

@end

@interface SiftTests : XCTestCase

@end

@implementation SiftTests {
    Sift *_sift;
    NSString *_rootDirPath;
}

- (void)setUp {
    [super setUp];
    NSString *rootDirName = [NSString stringWithFormat:@"testdata-%07d", arc4random_uniform(1 << 20)];
    _rootDirPath = [SFCacheDirPath() stringByAppendingPathComponent:rootDirName];
    _sift = [[Sift alloc] initWithRootDirPath:_rootDirPath];
}

- (void)tearDown {
    [[NSFileManager defaultManager] removeItemAtPath:_rootDirPath error:nil];
    [super tearDown];
}

- (void)testAppendEvent {
    [_sift unsetUserId];
    XCTAssertTrue([_sift appendEvent:[SiftEvent eventWithType:nil path:nil fields:nil]]);

    [_sift setUserId:@"1234"];
    XCTAssertTrue([_sift appendEvent:[SiftEvent eventWithType:nil path:nil fields:nil]]);
    
    XCTAssertFalse([_sift appendEvent:[SiftEvent eventWithType:nil path:nil fields:@{@"key": @"value"}] toQueue:nil]); //When queue is missing
    XCTAssertFalse([_sift appendEvent:[SiftEvent eventWithType:nil path:nil fields:@{@"key": @5436}]]); // Drop event due to incorrect contents
}

- (void)testAddEventQueue {
    SiftQueueConfig config = {
        .uploadWhenMoreThan = 65536,
        .uploadWhenOlderThan = 3600,
    };
    XCTAssertTrue([_sift addEventQueue: @"sift-test-default" config: config]);
}

- (void)testHasEventQueue {
    SiftQueueConfig config = {
        .uploadWhenMoreThan = 65536,
        .uploadWhenOlderThan = 3600,
    };
    XCTAssertFalse([_sift hasEventQueue:@"sift-test-default"]);
    XCTAssertTrue([_sift addEventQueue: @"sift-test-default" config: config]);
    XCTAssertTrue([_sift hasEventQueue:@"sift-test-default"]);
}

- (void)testRemoveEvent {
    SiftQueueConfig config = {
        .uploadWhenMoreThan = 65536,
        .uploadWhenOlderThan = 3600,
    };
    XCTAssertTrue([_sift addEventQueue: @"sift-test-default" config: config]);
    XCTAssertTrue([_sift hasEventQueue:@"sift-test-default"]);
    XCTAssertTrue([_sift removeEventQueue: @"sift-test-default"]);
    XCTAssertFalse([_sift removeEventQueue: @"sift-test-default"]); // Already removed
    XCTAssertFalse([_sift hasEventQueue:@"sift-test-default"]);
}

- (void)testSetAccountId {
    [_sift setAccountId:@"11"];
    XCTAssertEqual(_sift.accountId, @"11");
}

- (void)testSetBeaconKey {
    [_sift setBeaconKey:@"xxxx"];
    XCTAssertEqual(_sift.beaconKey, @"xxxx");
}

- (void)testSetUserId {
    [_sift setUserId:@"1234"];
    XCTAssertEqual(_sift.userId, @"1234");
}

- (void)testDisallowCollectingLocationData {
    XCTAssertFalse(_sift.disallowCollectingLocationData);
    [_sift setDisallowCollectingLocationData:YES];
    XCTAssertTrue(_sift.disallowCollectingLocationData);
}

- (void)testFailedUploadWhenNoEvent {
    _sift.accountId = @"account_id";
    _sift.beaconKey = @"beacon_key";
    _sift.userId = @"user_id";
    _sift.serverUrlFormat = @"mock+https://127.0.0.1/v3/accounts/%@/mobile_events";
    XCTAssertFalse([_sift upload: YES]);
}

- (void)testBucketArchive {
    NSString *archivePath = [self makeCollectorArchivePath];
    SiftIosAppStateCollector *_iosAppStateCollector = [[SiftIosAppStateCollector alloc] initWithArchivePath:archivePath];
    [_iosAppStateCollector archive];
    NSData *data = [NSData dataWithContentsOfFile:archivePath];
    XCTAssertNotNil(data);
    NSDictionary *actual = [self unarchiveData:data];
    XCTAssertEqualObjects([NSSet setWithArray:actual.allKeys], ([NSSet setWithObjects:@"bucket", @"lastCollectedAt", nil]));
    XCTAssertTrue([actual[@"bucket"] isKindOfClass:SiftTokenBucket.class]);
    XCTAssertTrue([actual[@"lastCollectedAt"] isKindOfClass:NSNumber.class]);
}

- (void)testCanCollectLocationData {
    NSString *archivePath = [self makeCollectorArchivePath];
    SiftIosAppStateCollector *collector = [[SiftIosAppStateCollector alloc] initWithArchivePath:archivePath];
    [self quietCollector:collector];
    SiftStubAuthorizationLocationManager *manager = [SiftStubAuthorizationLocationManager new];
    // Set on main, like the collector's own lazy creation.
    [collector setValue:manager forKey:@"_locationManager"];

    NSDictionary<NSNumber *, NSNumber *> *expected = @{
        @(kCLAuthorizationStatusAuthorizedAlways): @YES,
        @(kCLAuthorizationStatusAuthorizedWhenInUse): @YES,
        @(kCLAuthorizationStatusDenied): @NO,
        @(kCLAuthorizationStatusRestricted): @NO,
        @(kCLAuthorizationStatusNotDetermined): @NO,
    };
    for (NSNumber *status in expected) {
        manager.stubbedStatus = (CLAuthorizationStatus)status.intValue;
        XCTAssertEqual([collector canCollectLocationData], expected[status].boolValue, @"status %@", status);
    }

    collector.disallowCollectingLocationData = YES;
    manager.stubbedStatus = kCLAuthorizationStatusAuthorizedAlways;
    XCTAssertFalse([collector canCollectLocationData]);
    manager.stubbedStatus = kCLAuthorizationStatusAuthorizedWhenInUse;
    XCTAssertFalse([collector canCollectLocationData]);
}

- (void)testCollectWithTitle {
    SiftIosAppStateCollector *_iosAppStateCollector = [[SiftIosAppStateCollector alloc] initWithArchivePath:[self makeCollectorArchivePath]];
    [_iosAppStateCollector requestCollectionWithTitle:nil];
    
    XCTAssertTrue([_sift hasEventQueue: [_sift defaultQueueIdentifier]]);
}

- (void)testCollect {
    SiftQueueConfig config = {
        .uploadWhenMoreThan = 65536,
        .uploadWhenOlderThan = 3600,
    };
    [_sift addEventQueue: @"sift-devprops" config: config];
    
    [_sift collect];
    
    XCTAssertTrue([_sift hasEventQueue: [_sift defaultQueueIdentifier]]);
    XCTAssertTrue([_sift hasEventQueue: @"sift-devprops"]);
}

- (void)testPauseResume {
    SiftUploader *uploader = [_sift valueForKey:@"_uploader"];
    SiftIosAppStateCollector *collector = [_sift valueForKey:@"_iosAppStateCollector"];
    
    XCTAssertFalse([[uploader valueForKey:@"_isPaused"] boolValue]);
    XCTAssertFalse([[collector valueForKey:@"_isPaused"] boolValue]);
    
    [_sift pause];
    
    XCTAssertTrue([[uploader valueForKey:@"_isPaused"] boolValue]);
    XCTAssertTrue([[collector valueForKey:@"_isPaused"] boolValue]);

    // Test that multiple pause calls don't cause issues
    [_sift pause];
    XCTAssertTrue([[uploader valueForKey:@"_isPaused"] boolValue]);
    XCTAssertTrue([[collector valueForKey:@"_isPaused"] boolValue]);

    [_sift resume];
    XCTAssertFalse([[uploader valueForKey:@"_isPaused"] boolValue]);
    XCTAssertFalse([[collector valueForKey:@"_isPaused"] boolValue]);

    // Test that multiple resume calls don't cause issues
    [_sift resume];
    XCTAssertFalse([[uploader valueForKey:@"_isPaused"] boolValue]);
    XCTAssertFalse([[collector valueForKey:@"_isPaused"] boolValue]);
}

- (void)testSetScreenTitleIsUsedByLaterCollections {
    [self startCapturingAppendedEvents];
    SiftIosAppStateCollector *collector = [self makeQuietCollector];
    [_sift setValue:collector forKey:@"_iosAppStateCollector"];

    [_sift setScreenTitle:@"HomeScreen"];
    [_sift collect];
    [self drainCollector:collector];
    // Only the collect event: setScreenTitle: labels, it does not collect.
    XCTAssertEqual([self capturedEventCountWithTitle:@"HomeScreen"], 1);

    [_sift setScreenTitle:nil]; // Resets the label.
    [_sift collect];
    [self drainCollector:collector];
    XCTAssertEqual([self capturedEventCountWithTitle:@"HomeScreen"], 1);
}

@end
