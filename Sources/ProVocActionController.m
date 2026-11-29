//
//  ProVocActionController.m
//  ProVoc
//
//  Created by Simon Bovet on 03.11.05.
//  Copyright 2005 Arizona Software. All rights reserved.
//

#import "ProVocActionController.h"


@implementation ProVocActionController

+(id)actionControllerWithTitle:(NSString *)inTitle modalWindow:(NSWindow *)inWindow delegate:(id)inDelegate cancelSelector:(SEL)inCancelSelector
{
	ProVocActionController *controller = [[[self alloc] initWithTitle:inTitle delegate:inDelegate cancelSelector:inCancelSelector] autorelease];
	NSWindow *sheet = [controller window];
	[inWindow beginSheet:sheet completionHandler:^(NSModalResponse inResponse) {
		[controller sheetDidEnd:sheet returnCode:(int)inResponse contextInfo:nil];
	}];
	return controller;
}

-(id)initWithTitle:(NSString *)inTitle delegate:(id)inDelegate cancelSelector:(SEL)inCancelSelector
{
	if (self = [super initWithWindowNibName:@"ProVocAction"]) {
		mActionTitle = [inTitle retain];
		mDelegate = inDelegate;
		mCancelSelector = inCancelSelector;
	}
	return self;
}

-(NSString *)actionTitle
{
	return mActionTitle;
}

-(float)progress
{
	return mProgress;
}

-(void)setProgress:(id)inProgress
{
	float progress = [inProgress floatValue];
	if (mProgress != progress) {
		[self willChangeValueForKey:@"progress"];
		mProgress = progress;
		[self didChangeValueForKey:@"progress"];
	}
}

-(void)finish
{
	[[[self window] sheetParent] endSheet:[self window] returnCode:NSModalResponseOK];
}

-(void)sheetDidEnd:(NSWindow *)inSheet returnCode:(int)inReturnCode contextInfo:(void *)inContextInfo
{
	[inSheet orderOut:nil];
	if (inReturnCode == NSModalResponseCancel)
		[mDelegate performSelector:mCancelSelector withObject:self];
}

-(IBAction)cancel:(id)inSender
{
	[[[self window] sheetParent] endSheet:[self window] returnCode:NSModalResponseCancel];
}

@end
