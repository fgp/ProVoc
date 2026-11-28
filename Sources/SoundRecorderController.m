//
//  SoundRecorderController.m
//  ProVoc
//
//  Created by Mike Holman on 25/07/2013.
//
//

#import "SoundRecorderController.h"

@implementation SoundRecorderController

+ (SoundRecorderController *)sharedController;
{
	static SoundRecorderController *sharedController = nil;
	if (!sharedController)
		sharedController = [[SoundRecorderController alloc] init];
	return sharedController;
}

+ (SoundRecorderController *)sharedGrabber;
{
	return [self sharedController];
}

- (NSString *)captureMovie;
{
    return nil;
}

- (NSImage *)captureImage;
{
    return nil;
}

@end
