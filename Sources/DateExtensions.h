//
//  DateExtensions.h
//  ProVoc
//
//  Created by Simon Bovet on 25.02.06.
//  Copyright 2006 Arizona Software. All rights reserved.
//

#import <Cocoa/Cocoa.h>


@interface NSDate (Extensions)

-(NSDate *)beginningOfDay;
-(NSDate *)beginningOfNextDay;
-(NSDate *)previousDay;
-(NSDate *)nextDay;

-(NSDate *)beginningOfWeek;
-(NSDate *)beginningOfNextWeek;
-(NSDate *)previousWeek;
-(NSDate *)nextWeek;

-(NSDate *)beginningOfMonth;
-(NSDate *)beginningOfNextMonth;
-(NSDate *)previousMonth;
-(NSDate *)nextMonth;

-(BOOL)isToday;
-(BOOL)isYersterday;

-(BOOL)isBetweenDate:(NSDate *)inFrom andDate:(NSDate *)inTo;

// Replacement for the removed dateWithString: (format "YYYY-MM-DD HH:MM:SS +HHMM", as in -description)
+(NSDate *)dateWithDescription:(NSString *)inDescription;
// Replacement for the removed descriptionWithCalendarFormat:timeZone:locale: for strftime-like formats
// (%A %a %B %b %d %e %H %I %M %S %p %Y %y %m %j %Z %z %%), in the local time zone
-(NSString *)descriptionWithCalendarFormat:(NSString *)inFormat locale:(NSLocale *)inLocale;
// Short date in the current locale (replacement for the NSShortDateFormatString user default)
-(NSString *)shortDateDescription;

-(int)year;
-(int)month;

@end
