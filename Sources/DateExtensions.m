//
//  DateExtensions.m
//  ProVoc
//
//  Created by Simon Bovet on 25.02.06.
//  Copyright 2006 Arizona Software. All rights reserved.
//

#import "DateExtensions.h"


@implementation NSDate (Extensions)

+(NSDate *)dateWithDescription:(NSString *)inDescription
{
	static NSDateFormatter *formatter = nil;
	if (!formatter) {
		formatter = [[NSDateFormatter alloc] init];
		[formatter setLocale:[[[NSLocale alloc] initWithLocaleIdentifier:@"en_US_POSIX"] autorelease]];
		[formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss Z"];
	}
	return [formatter dateFromString:inDescription];
}

// Converts a strftime-like format to an NSDateFormatter (Unicode) pattern
static NSString *PatternForCalendarFormat(NSString *inFormat)
{
	NSMutableString *pattern = [NSMutableString string];
	NSMutableString *literal = [NSMutableString string];
	NSUInteger i, n = [inFormat length];
	for (i = 0; i < n; i++) {
		unichar c = [inFormat characterAtIndex:i];
		NSString *code = nil;
		if (c == '%' && i + 1 < n) {
			unichar d = [inFormat characterAtIndex:i + 1];
			switch (d) {
				case 'A': code = @"EEEE"; break;
				case 'a': code = @"EEE"; break;
				case 'B': code = @"MMMM"; break;
				case 'b': code = @"MMM"; break;
				case 'd': code = @"dd"; break;
				case 'e': code = @"d"; break;
				case 'H': code = @"HH"; break;
				case 'I': code = @"hh"; break;
				case 'M': code = @"mm"; break;
				case 'S': code = @"ss"; break;
				case 'p': code = @"a"; break;
				case 'Y': code = @"yyyy"; break;
				case 'y': code = @"yy"; break;
				case 'm': code = @"MM"; break;
				case 'j': code = @"DDD"; break;
				case 'Z': code = @"zzz"; break;
				case 'z': code = @"xx"; break;
				case '%': [literal appendString:@"%"]; i++; continue;
			}
			if (code)
				i++;
		}
		if (code) {
			if ([literal length] > 0) {
				[pattern appendFormat:@"'%@'", [literal stringByReplacingOccurrencesOfString:@"'" withString:@"''"]];
				[literal setString:@""];
			}
			[pattern appendString:code];
		} else
			[literal appendFormat:@"%C", c];
	}
	if ([literal length] > 0)
		[pattern appendFormat:@"'%@'", [literal stringByReplacingOccurrencesOfString:@"'" withString:@"''"]];
	return pattern;
}

-(NSString *)descriptionWithCalendarFormat:(NSString *)inFormat locale:(NSLocale *)inLocale
{
	NSDateFormatter *formatter = [[[NSDateFormatter alloc] init] autorelease];
	[formatter setLocale:inLocale];
	[formatter setDateFormat:PatternForCalendarFormat(inFormat)];
	return [formatter stringFromDate:self];
}

-(NSString *)shortDateDescription
{
	NSDateFormatter *formatter = [[[NSDateFormatter alloc] init] autorelease];
	[formatter setDateStyle:NSDateFormatterShortStyle];
	[formatter setTimeStyle:NSDateFormatterNoStyle];
	return [formatter stringFromDate:self];
}

-(NSDate *)beginningOfDay
{
	NSMutableString *description = [[self description] mutableCopy];
	[description replaceCharactersInRange:NSMakeRange(11, 8) withString:@"00:00:00"];
	NSDate *date = [NSDate dateWithDescription:description];
	[description release];
	return date;
}

-(NSDate *)beginningOfNextDay
{
	return [[self beginningOfDay] nextDay];
}

-(NSDate *)previousDay
{
	return [self dateByAddingTimeInterval:-24 * 60 * 60];
}

-(NSDate *)nextDay
{
	return [self dateByAddingTimeInterval:24 * 60 * 60];
}

-(NSDate *)beginningOfWeek
{
	return [[self beginningOfNextWeek] previousWeek];
}

-(NSDate *)beginningOfNextWeek
{
	return [[self beginningOfDay] nextDay];
}

-(NSDate *)previousWeek
{
	return [self dateByAddingTimeInterval:-7 * 24 * 60 * 60];
}

-(NSDate *)nextWeek
{
	return [self dateByAddingTimeInterval:7 * 24 * 60 * 60];
}

-(NSDate *)beginningOfMonth
{
	NSMutableString *description = [[self description] mutableCopy];
	[description replaceCharactersInRange:NSMakeRange(8, 11) withString:@"01 03:00:00"];
	NSDate *date = [NSDate dateWithDescription:description];
	[description release];
	return date;
}

-(NSDate *)beginningOfNextMonth
{
	return [[self beginningOfMonth] nextMonth];
}

-(int)year
{
	return [[[self description] substringWithRange:NSMakeRange(0, 4)] intValue];
}

-(int)month
{
	return [[[self description] substringWithRange:NSMakeRange(5, 2)] intValue];
}

-(NSDate *)previousMonth
{
	int year = [self year];
	int month = [self month];
	if (month > 1)
		month--;
	else {
		year--;
		month = 12;
	}
	NSMutableString *description = [[self description] mutableCopy];
	[description replaceCharactersInRange:NSMakeRange(0, 4) withString:[NSString stringWithFormat:@"%04i", year]];
	[description replaceCharactersInRange:NSMakeRange(5, 2) withString:[NSString stringWithFormat:@"%02i", month]];
	NSDate *date = [NSDate dateWithDescription:description];
	[description release];
	return date;
}

-(NSDate *)nextMonth
{
	int year = [self year];
	int month = [self month];
	if (month < 12)
		month++;
	else {
		year++;
		month = 1;
	}
	NSMutableString *description = [[self description] mutableCopy];
	[description replaceCharactersInRange:NSMakeRange(0, 4) withString:[NSString stringWithFormat:@"%04i", year]];
	[description replaceCharactersInRange:NSMakeRange(5, 2) withString:[NSString stringWithFormat:@"%02i", month]];
	NSDate *date = [NSDate dateWithDescription:description];
	[description release];
	return date;
}

-(BOOL)isToday
{
	NSDate *date = [NSDate date];
	return [self isBetweenDate:[date beginningOfDay] andDate:[date beginningOfNextDay]];
}

-(BOOL)isYersterday
{
	NSDate *date = [[NSDate date] previousDay];
	return [self isBetweenDate:[date beginningOfDay] andDate:[date beginningOfNextDay]];
}

-(BOOL)isBetweenDate:(NSDate *)inFrom andDate:(NSDate *)inTo
{
	return [inFrom compare:self] != NSOrderedDescending && [self compare:inTo] == NSOrderedAscending;
}

@end
