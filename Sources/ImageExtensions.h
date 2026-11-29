//
//  ImageExtensions.h
//  ProVoc
//
//  Created by Simon Bovet on 09.01.06.
//  Copyright 2006 Arizona Software. All rights reserved.
//

#import <Cocoa/Cocoa.h>


@interface NSImage (Extensions)

-(void)drawScaledProportionallyInRect:(NSRect)inRect fraction:(float)inFraction;
// Replacement for the removed dissolveToPoint:/compositeToPoint: : draws the image upright at its
// natural size with its visual bottom-left corner at inPoint, also in flipped graphics contexts
-(void)drawWithBottomLeftAtPoint:(NSPoint)inPoint operation:(NSCompositingOperation)inOperation fraction:(CGFloat)inFraction;

@end

@interface NSImage (Badge)

+(NSImage *)badgeImageWithNumber:(NSInteger)inNumber;

@end
