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
BOOL PVDataLooksLikeKeyedArchive(NSData *inData);	// cheap plist-header check, to probe arbitrary files without logging errors

// Archived colors in user defaults. Versions before this one stored them with NSArchiver; they are
// now stored with NSKeyedArchiver, but both formats are still read.
NSData *PVArchivedColorData(NSColor *inColor);			// keyed archive
NSColor *PVColorFromArchivedData(NSData *inData);		// keyed or legacy archive; nil if unreadable
NSData *PVKeyedArchiveDataFromAnyArchive(NSData *inData);	// converts legacy data; returns nil if unreadable
NSArray *PVLabelsWithKeyedColorData(NSArray *inLabels);	// converts PVLabelColorData of each label; returns inLabels if nothing changed

@interface NSUserDefaults (ArchivedColorMigration)
// Converts all colors stored with NSArchiver (needed by the NSKeyedUnarchiveFromData bindings) to keyed archives.
-(void)migrateArchivedColors;
@end


@interface PseudoKeyedArchiver : NSArchiver


@end

@interface PseudoKeyedUnarchiver : NSUnarchiver

@end