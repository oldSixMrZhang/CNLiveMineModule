//
//  CNLiveUserInfoNotification.m
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright (c) 2019 153993236@qq.com. All rights reserved.
//

#import "CNLiveUserInfoNotification.h"

@implementation CNLiveUserInfoNotification

NSString * const kCNLiveUserInfoUpdateNotification = @"CNLiveUserInfoUpdateNotification";

+ (void)postUserInfoUpdateNotificationType:(CNLiveUserInfoDataType)type info:(id)info{
    NSDictionary *dic = @{@"dataType":@(type),@"info":info};
    [[NSNotificationCenter defaultCenter] postNotificationName:kCNLiveUserInfoUpdateNotification object:nil userInfo:dic];
    
}

+ (void)addUserInfoUpdateObserver:(id)observer selector:(SEL)selector{
    [[NSNotificationCenter defaultCenter] addObserver:observer selector:selector name:kCNLiveUserInfoUpdateNotification object:nil];
    
}

+ (void)removeObserver:(id)observer{
    [[NSNotificationCenter defaultCenter] removeObserver:observer];

}

@end
