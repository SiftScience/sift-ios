//
//  XCTestCase+SiftCollector.h
//  SiftTests
//
//  Copyright © 2026 Sift Science. All rights reserved.
//

@import XCTest;

#import "SiftEvent.h"
#import "SiftEvent+Private.h"
#import "SiftIosAppStateCollector.h"

/** Shared test helpers: SiftIosAppStateCollector collections and archive round-trips. */
@interface XCTestCase (SiftCollector)

/**
 * A collector whose periodic timer won't collect during the test (a collection
 * "just happened"), with the production rate limit. It never collects location.
 */
- (SiftIosAppStateCollector *)makeQuietCollector;

/** A unique collector archive path in the cache dir, removed on teardown. */
- (NSString *)makeCollectorArchivePath;

/** Keep `collector`'s periodic timer from collecting (a collection "just happened"). */
- (void)quietCollector:(SiftIosAppStateCollector *)collector;

/**
 * Archive `object` and unarchive it again (secure coding off), asserting each step
 * reports no error. Returns the decoded object.
 */
- (id)roundTripObject:(id)object;

/** Decode the root object of keyed-archive `data` (secure coding off), asserting no error. */
- (id)unarchiveData:(NSData *)data;

/**
 * Stub -[Sift appendEvent:] for the rest of the test: events are recorded
 * instead of queued. Restored on teardown. Events from any collector are recorded.
 */
- (void)startCapturingAppendedEvents;

/** Number of captured events whose window_root_view_controller_titles is @[title]. */
- (NSUInteger)capturedEventCountWithTitle:(NSString *)title;

/** Wait until every block already queued on the main queue has run. */
- (void)flushMainQueue;

/**
 * Wait until every collection already requested from `collector` has appended
 * its event, including the collector's heading delay (about 4.5 s).
 */
- (void)drainCollector:(SiftIosAppStateCollector *)collector;

@end
