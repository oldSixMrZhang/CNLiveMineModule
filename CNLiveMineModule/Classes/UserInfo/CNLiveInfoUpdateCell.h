//
//  CNLiveInfoUpdateCell.m
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright (c) 2019 153993236@qq.com. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
static NSString * const kCNLiveInfoUpdateCell = @"CNLiveInfoUpdateCell";

@interface CNLiveInfoUpdateCell : UITableViewCell
@property (nonatomic, copy) NSString *text;
@property (nonatomic, assign) BOOL isShow;

@end

NS_ASSUME_NONNULL_END
