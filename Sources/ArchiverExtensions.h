//
//  ArchiverExtensions.h
//  ProVoc
//
//  Created by Simon Bovet on 07.05.06.
//  Copyright 2006 Arizona Software. All rights reserved.
//

#import <Cocoa/Cocoa.h>

// Keyed archiving without secure coding, equivalent to the deprecated
// +archivedDataWithRootObject: / +unarchiveObjectWithData: (existing documents contain arbitrary
// ProVoc classes and were written without secure coding). Both return nil on failure.
NSData *PVKeyedArchivedData(id inObject);
id PVKeyedUnarchivedObject(NSData *inData);


@interface PseudoKeyedArchiver : NSArchiver


@end

@interface PseudoKeyedUnarchiver : NSUnarchiver

@end