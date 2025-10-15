//
//  CNLiveUserInfoNotification.m
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright (c) 2019 153993236@qq.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "CNLiveUserInfoModel.h"

NS_ASSUME_NONNULL_BEGIN
extern NSString * const kCNLiveUserInfoUpdateNotification;

@interface CNLiveUserInfoNotification : NSObject
+ (void)postUserInfoUpdateNotificationType:(CNLiveUserInfoDataType)type info:(id)info;
//NSDictionary *dic = @{@"type":@(type),@"info":info};
+ (void)addUserInfoUpdateObserver:(id)observer selector:(SEL)selector;

+ (void)removeObserver:(id)observer;

@end

NS_ASSUME_NONNULL_END
