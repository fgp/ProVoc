//
//  WindowExtensions.h
//  ProVoc
//
//  Created by Simon Bovet on 08.10.05.
//  Copyright 2005 Arizona Software. All rights reserved.
//

#import <Cocoa/Cocoa.h>


@interface NSWindow (Shake)

-(void)shake;

-(void)setContentSize:(NSSize)inSize keepTopLeftCorner:(BOOL)inKeepTopLeftCorner;

@end


@interface NSView (ClassSubview)

-(NSView *)subviewOfClass:(Class)inClass;

@end


@interface NSAlert (Buttons)

// Runs a modal alert. The default button title falls back to "OK" when nil; nil alternate and
// other titles mean no such button. Returns NSAlertFirstButtonReturn (default),
// NSAlertSecondButtonReturn (alternate) or NSAlertThirdButtonReturn (other).
+(NSModalResponse)runAlertWithTitle:(NSString *)inTitle message:(NSString *)inMessage defaultButton:(NSString *)inDefault alternateButton:(NSString *)inAlternate otherButton:(NSString *)inOther;

@end
