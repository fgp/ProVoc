//
//  ArchiverExtensions.m
//  ProVoc
//
//  Created by Simon Bovet on 07.05.06.
//  Copyright 2006 Arizona Software. All rights reserved.
//

#import "ArchiverExtensions.h"

NSData *PVKeyedArchivedData(id inObject)
{
	NSError *error = nil;
	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:inObject requiringSecureCoding:NO error:&error];
	if (!data)
		NSLog(@"ProVoc: could not archive %@: %@", [inObject class], error);
	return data;
}

id PVKeyedUnarchivedObject(NSData *inData)
{
	if (!inData)
		return nil;
	NSError *error = nil;
	NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:inData error:&error];
	if (!unarchiver) {
		NSLog(@"ProVoc: could not read archive: %@", error);
		return nil;
	}
	unarchiver.requiresSecureCoding = NO;
	id object = [unarchiver decodeObjectForKey:NSKeyedArchiveRootObjectKey];
	[unarchiver finishDecoding];
	[unarchiver release];
	return object;
}


static BOOL PVDataLooksLikeKeyedArchive(NSData *inData)
{
	// Keyed archives are binary (or, rarely, XML) property lists, NSArchiver data is a typedstream
	const char *bytes = [inData bytes];
	NSUInteger length = [inData length];
	return (length >= 6 && memcmp(bytes, "bplist", 6) == 0) || (length >= 5 && memcmp(bytes, "<?xml", 5) == 0);
}

static id PVUnarchivedObjectFromAnyArchive(NSData *inData, BOOL *outWasKeyed)
{
	if (outWasKeyed)
		*outWasKeyed = NO;
	if (![inData isKindOfClass:[NSData class]] || [inData length] == 0)
		return nil;
	if (PVDataLooksLikeKeyedArchive(inData)) {
		id object = nil;
		@try {
			object = PVKeyedUnarchivedObject(inData);
		} @catch (NSException *exception) {
		}
		if (object) {
			if (outWasKeyed)
				*outWasKeyed = YES;
			return object;
		}
	}
	id object = nil;
	// NSUnarchiver is deprecated, but it is the only way to read preferences written by older
	// versions of ProVoc with NSArchiver. This is the only place where it is used.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
	@try {
		object = [NSUnarchiver unarchiveObjectWithData:inData];
	} @catch (NSException *exception) {
		object = nil;
	}
#pragma clang diagnostic pop
	return object;
}

NSData *PVArchivedColorData(NSColor *inColor)
{
	return PVKeyedArchivedData(inColor);
}

NSColor *PVColorFromArchivedData(NSData *inData)
{
	id object = PVUnarchivedObjectFromAnyArchive(inData, NULL);
	return [object isKindOfClass:[NSColor class]] ? object : nil;
}

NSData *PVKeyedArchiveDataFromAnyArchive(NSData *inData)
{
	BOOL wasKeyed;
	id object = PVUnarchivedObjectFromAnyArchive(inData, &wasKeyed);
	if (!object)
		return nil;
	return wasKeyed ? inData : PVKeyedArchivedData(object);
}

NSArray *PVLabelsWithKeyedColorData(NSArray *inLabels)
{
	if (![inLabels isKindOfClass:[NSArray class]])
		return inLabels;
	BOOL changed = NO;
	NSMutableArray *labels = [NSMutableArray arrayWithCapacity:[inLabels count]];
	for (id label in inLabels) {
		NSData *data = [label isKindOfClass:[NSDictionary class]] ? label[@"ColorData"] : nil;
		NSData *keyedData = data ? PVKeyedArchiveDataFromAnyArchive(data) : nil;
		if (keyedData && keyedData != data) {
			label = [[label mutableCopy] autorelease];
			label[@"ColorData"] = keyedData;
			changed = YES;
		}
		[labels addObject:label];
	}
	return changed ? labels : inLabels;
}

@implementation NSUserDefaults (ArchivedColorMigration)

-(void)migrateArchivedColors
{
	// Keys bound with NSKeyedUnarchiveFromData in the nibs (Preferences, ProVocTester, ProVocCardController)
	for (NSString *key in @[@"testBackgroundColor", @"commentTextColor", @"cardBackgroundColor", @"cardTextColor"]) {
		NSData *data = [self objectForKey:key];
		NSData *keyedData = [data isKindOfClass:[NSData class]] ? PVKeyedArchiveDataFromAnyArchive(data) : nil;
		if (keyedData && keyedData != data)
			[self setObject:keyedData forKey:key];
	}
	NSArray *labels = [self objectForKey:@"Labels"];
	NSArray *keyedLabels = PVLabelsWithKeyedColorData(labels);
	if (keyedLabels != labels)
		[self setObject:keyedLabels forKey:@"Labels"];
}

@end

@implementation PseudoKeyedArchiver

-(void)encodeBool:(BOOL)value forKey:(NSString *)key
{
    [self encodeValueOfObjCType:@encode(BOOL) at:&value];
}

-(void)encodeBytes:(const uint8_t *)bytesp length:(NSUInteger)lenv forKey:(NSString *)key
{
    [self encodeBytes:bytesp length:lenv];
}

-(void)encodeConditionalObject:(id)object forKey:(NSString *)key
{
    [self encodeConditionalObject:object];
}

-(void)encodeDouble:(double)value forKey:(NSString *)key
{
    [self encodeValueOfObjCType:@encode(double) at:&value];
}

-(void)encodeFloat:(float)value forKey:(NSString *)key
{
    [self encodeValueOfObjCType:@encode(float) at:&value];
}

-(void)encodeInt:(int)value forKey:(NSString *)key
{
    [self encodeValueOfObjCType:@encode(int) at:&value];
}

/*
-(void)encodeInt32:forKey:(NSString *)key


-(void)encodeInt64:forKey:(NSString *)key
*/

-(void)encodeObject:(id)object forKey:(NSString *)key
{
    [self encodeObject:object];
}

-(void)encodePoint:(NSPoint)point forKey:(NSString *)key
{
    [self encodePoint:point];
}

-(void)encodeRect:(NSRect)rect forKey:(NSString *)key
{
    [self encodeRect:rect];
}

-(void)encodeSize:(NSSize)size forKey:(NSString *)key
{
    [self encodeSize:size];
}

@end

@implementation PseudoKeyedUnarchiver

-(BOOL)decodeBoolForKey:(NSString *)key
{
    BOOL value;
    [self decodeValueOfObjCType:@encode(BOOL) at:&value];
    return value;
}

-(const uint8_t *)decodeBytesForKey:(NSString *)key returnedLength:(NSUInteger*)lengthp
{
    return [self decodeBytesWithReturnedLength:lengthp];
}

-(double)decodeDoubleForKey:(NSString *)key
{
    double value;
    [self decodeValueOfObjCType:@encode(double) at:&value];
    return value;
}

-(float)decodeFloatForKey:(NSString *)key
{
    float value;
    [self decodeValueOfObjCType:@encode(float) at:&value];
    return value;
}

-(int)decodeIntForKey:(NSString *)key
{
    int value;
    [self decodeValueOfObjCType:@encode(int) at:&value];
    return value;
}

/*
- decodeInt32ForKey:(NSString *)key


- decodeInt64ForKey:(NSString *)key

*/

-(id)decodeObjectForKey:(NSString *)key
{
    return [self decodeObject];
}

-(NSPoint)decodePointForKey:(NSString *)key
{
    return [self decodePoint];
}

-(NSSize)decodeSizeForKey:(NSString *)key
{
    return [self decodeSize];
}

-(NSRect)decodeRectForKey:(NSString *)key
{
    return [self decodeRect];
}

@end
