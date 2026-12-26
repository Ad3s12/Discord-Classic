//
//  DCOwnAccountInfoManagementController.m
//  Discord Classic
//
//  Created by XML on 03/01/25.
//  Copyright (c) 2025 bag.xml. All rights reserved.
//

#import "DCInterfaceStyle.h"
#import "DCOwnAccountInfoManagementController.h"
#include "DCUser.h"
#include <Foundation/Foundation.h>
#import "SDWebImageManager.h"
#import "DCContentManager.h"

@interface DCOwnAccountInfoManagementController ()

@end

@implementation DCOwnAccountInfoManagementController

/*
 @property (weak, nonatomic) IBOutlet UIImageView *pfp;
 @property (weak, nonatomic) IBOutlet UIImageView *banner;

 @property (weak, nonatomic) IBOutlet UIView *bannerView;

 @property (weak, nonatomic) IBOutlet UILabel *pronouns;
 @property (weak, nonatomic) IBOutlet UILabel *username;
 @property (weak, nonatomic) IBOutlet UILabel *trueusername;

 @property (weak, nonatomic) IBOutlet UITextView *bio;

 @property (weak, nonatomic) IBOutlet UILabel *email;
 @property (weak, nonatomic) IBOutlet UILabel *phoneNumber;
 @property (weak, nonatomic) IBOutlet UILabel *userID;
 @property (weak, nonatomic) IBOutlet UITextField *token;

 userInfo[@"username"] = [d valueForKeyPath:@"user.username"];
 userInfo[@"global_name"] = [d valueForKeyPath:@"user.global_name"];
 userInfo[@"phone"] = [d valueForKeyPath:@"user.phone"];
 userInfo[@"email"] = [d valueForKeyPath:@"user.email"];
 userInfo[@"bio"] = [d valueForKeyPath:@"user.bio"];
 userInfo[@"banner"] = [d valueForKeyPath:@"user.banner"];
 userInfo[@"banner_color"] = [d valueForKeyPath:@"user.banner_color"];
 userInfo[@"clan"] = [d valueForKeyPath:@"user.clan"];
 userInfo[@"id"] = [d valueForKeyPath:@"user.id"];
 userInfo[@"connectedAccounts"] = [d valueForKeyPath:@"connected_accounts"];
 */

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation {
    if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
        return (interfaceOrientation != UIInterfaceOrientationPortraitUpsideDown);
    }
    return (interfaceOrientation == UIInterfaceOrientationPortrait);
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (NSUInteger)supportedInterfaceOrientations {
    if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
        return UIInterfaceOrientationMaskAllButUpsideDown;
    }
    return UIInterfaceOrientationMaskPortrait;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
        self.extendedLayoutIncludesOpaqueBars = NO;
    }
    self.tableView.backgroundView = nil;
    self.tableView.backgroundColor = [UIColor colorWithRed:0.1215686f green:0.1254902f blue:0.1411765f alpha:1.0f];
    [DCInterfaceStyle applyNavigationTitleStyleToBar:self.navigationController.navigationBar];
    [self.navigationController.navigationBar
        setBackgroundImage:[DCInterfaceStyle navigationBarBackgroundImage]
             forBarMetrics:UIBarMetricsDefault];
    [DCInterfaceStyle setNavigationTitle:[NSString
        stringWithFormat:@"Me (%@)", DCServerCommunicator.sharedInstance.currentUserInfo.globalName] forItem:self.navigationItem];
    self.navigationItem.backBarButtonItem =
        [DCInterfaceStyle navigationBackButtonItemWithTitle:self.navigationItem.title];
    [self.doneButton setBackgroundImage:[DCInterfaceStyle primaryBarButtonBackgroundImage]
                               forState:UIControlStateNormal
                             barMetrics:UIBarMetricsDefault];
    [self.doneButton setBackgroundImage:[DCInterfaceStyle primaryBarButtonPressedBackgroundImage]
                               forState:UIControlStateHighlighted
                             barMetrics:UIBarMetricsDefault];
    [self.settingsButton setBackgroundImage:[DCInterfaceStyle barButtonBackgroundImage]
                                  forState:UIControlStateNormal
                                barMetrics:UIBarMetricsDefault];
    [self.settingsButton
     setBackgroundImage:[DCInterfaceStyle barButtonPressedBackgroundImage]
     forState:UIControlStateHighlighted
     barMetrics:UIBarMetricsDefault];

    DCUserInfo *userInfo =
        DCServerCommunicator.sharedInstance.currentUserInfo;

    self.trueusername.text = userInfo.username;
    self.username.text     = userInfo.globalName;
    self.pronouns.text     = userInfo.pronouns;

    self.bio.text = userInfo.bio;

    self.email.text = userInfo.email;
    if ([userInfo.phone isKindOfClass:[NSNull class]]) {
        self.phoneNumber.text = @"None";
    } else {
        self.phoneNumber.text = userInfo.phone;
    }

    self.userID.text = userInfo.id;
    dispatch_async(
        dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0),
        ^{
            NSURL *avatarURL = [NSURL
                URLWithString:[NSString
                                  stringWithFormat:
                                      @"https://cdn.discordapp.com/avatars/%@/%@.png?size=160",
                                      userInfo.id,
                                      userInfo.avatar]];

            SDWebImageManager *manager = [SDWebImageManager sharedManager];
            [manager downloadImageWithURL:avatarURL
                                  options:0
                                 progress:nil
                                completed:^(UIImage *retrievedImage, NSError *error, SDImageCacheType cacheType, BOOL finished, NSURL *imageURL) { @autoreleasepool {
                                    if (!retrievedImage || !finished) {
                                        NSLog(@"Failed to download avatar with URL %@: %@", avatarURL, error);
                                        return;
                                    }
                                    UIImage *rounded = [DCContentManager roundedImage:retrievedImage size:80];
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                        self.pfp.image = rounded;
                                    });
                                }}];
        }
    );

    if (userInfo.banner && ![userInfo.banner isKindOfClass:[NSNull class]]) {
        NSURL *url   = [NSURL
            URLWithString:[NSString
                              stringWithFormat:@"https://cdn.discordapp.com/banners/%@/%@.png?size=640",
                                               userInfo.id,
                                               userInfo.banner]];
        NSData *data = [NSData dataWithContentsOfURL:url];
        dispatch_async(dispatch_get_main_queue(), ^{
            self.banner.image = [UIImage imageWithData:data];
        });
    } else {
        if (![userInfo.bannerColor isKindOfClass:[NSNull class]]) {
            UIColor *backgroundColor = [UIColorHex
                colorWithHexString:userInfo.bannerColor];
            if (backgroundColor) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    self.bannerView.backgroundColor = backgroundColor;
                });
            }
        }
    }


    NSDictionary *connections = userInfo.connectedAccounts;
    self.activeConnections    = connections;
    // Token

    self.token.text = DCServerCommunicator.sharedInstance.token;
}


- (NSInteger)tableView:(UITableView *)tableView
    numberOfRowsInSection:(NSInteger)section {
    if ([[NSUserDefaults standardUserDefaults] boolForKey:@"hackyMode"] == NO) {
        if (self.activeConnections.count == 0) {
            self.noConnections = YES;
            return 1;
        } else {
            self.noConnections = NO;
            return self.activeConnections.count;
        }
    }
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.noConnections == NO) {
        DCConnectedAccountsCell *cell =
            [tableView dequeueReusableCellWithIdentifier:@"Connection"];

        NSArray *accountsArray    = (NSArray *)self.activeConnections;
        NSDictionary *accountDict = accountsArray[indexPath.row];
        cell.name.text            = accountDict[@"name"];
        cell.typeIcon.image       = [DCInterfaceStyle connectedAccountIconForType:accountDict[@"type"]];

        // steam, playstation, domain

        if ([accountDict[@"type"] isEqualToString:@"youtube"]) {
            cell.type.text      = @"YouTube";

        } else if ([accountDict[@"type"] isEqualToString:@"twitter"]) {
            cell.type.text      = @"Twitter";

        } else if ([accountDict[@"type"] isEqualToString:@"bluesky"]) {
            cell.type.text      = @"BlueSky";

        } else if ([accountDict[@"type"] isEqualToString:@"twitch"]) {
            cell.type.text      = @"Twitch";

        } else if ([accountDict[@"type"] isEqualToString:@"reddit"]) {
            cell.type.text      = @"Reddit";

        } else if ([accountDict[@"type"] isEqualToString:@"xbox"]) {
            cell.type.text      = @"Xbox-Live";

        } else if ([accountDict[@"type"] isEqualToString:@"steam"]) {
            cell.type.text      = @"Steam";

        } else if ([accountDict[@"type"] isEqualToString:@"playstation"]) {
            cell.type.text      = @"PlayStationNetwork";

        } else if ([accountDict[@"type"] isEqualToString:@"domain"]) {
            cell.type.text      = @"Domain/Website";

        } else if ([accountDict[@"type"] isEqualToString:@"spotify"]) {
            cell.type.text      = @"Spotify";

        } else if ([accountDict[@"type"] isEqualToString:@"github"]) {
            cell.type.text      = @"GitHub";

        } else if ([accountDict[@"type"] isEqualToString:@"contacts"]) {
            cell.type.text      = @"Contacts";

        } else {
            cell.type.text      = accountDict[@"type"];
        }

        return cell;
    } else if (self.noConnections == YES) {
        UITableViewCell *cell =
            [tableView dequeueReusableCellWithIdentifier:@"No-Connection"];
        if (!cell) {
            cell = UITableViewCell.new;
        }
        return cell;
    }
    NSAssert(0, @"Unexpected state");
    abort();
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    UIView *header = self.tableView.tableHeaderView;
    CGFloat targetWidth = CGRectGetWidth(self.tableView.bounds);
    if (header && targetWidth > 320.0f) {
        BOOL changed = NO;
        CGRect hf = header.frame;
        if (fabs(hf.size.width - targetWidth) > 0.5f) {
            hf.size.width = targetWidth;
            header.frame = hf;
            changed = YES;
        }
        for (UIView *sub in header.subviews) {
            CGRect sf = sub.frame;
            if (sf.size.width >= 318.0f && sf.origin.x <= 1.0f) {
                sf.size.width = targetWidth - sf.origin.x;
                sub.frame = sf;
                sub.autoresizingMask |= UIViewAutoresizingFlexibleWidth;
            }
        }
        if (self.bannerView) {
            CGRect bf = self.bannerView.frame;
            if (fabs(bf.size.width - targetWidth) > 0.5f) {
                bf.size.width = targetWidth;
                self.bannerView.frame = bf;
            }
            for (UIView *sub in self.bannerView.subviews) {
                if ([sub isKindOfClass:[UIImageView class]]) {
                    CGRect sf = sub.frame;
                    if (sf.size.width >= 318.0f && sf.origin.x <= 1.0f) {
                        sf.size.width = targetWidth - sf.origin.x;
                        sub.frame = sf;
                        sub.autoresizingMask |= UIViewAutoresizingFlexibleWidth;
                    }
                }
            }
        }
        if (self.username) {
            CGRect uf = self.username.frame;
            uf.size.width = targetWidth - uf.origin.x - 16.0f;
            self.username.frame = uf;
        }
        if (self.trueusername) {
            CGRect tf = self.trueusername.frame;
            tf.size.width = targetWidth - tf.origin.x - 16.0f;
            self.trueusername.frame = tf;
        }
        if (self.pronouns) {
            CGRect pf = self.pronouns.frame;
            pf.size.width = targetWidth - pf.origin.x - 16.0f;
            self.pronouns.frame = pf;
        }
        if (changed) {
            self.tableView.tableHeaderView = header;
        }
    }
}

- (void)tableView:(UITableView *)tableView
  willDisplayCell:(UITableViewCell *)cell
forRowAtIndexPath:(NSIndexPath *)indexPath {
    cell.backgroundColor = [UIColor clearColor];
    cell.contentView.backgroundColor = [UIColor clearColor];
}

- (CGFloat)tableView:(UITableView *)tableView
    heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 120;
}


- (IBAction)return:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
