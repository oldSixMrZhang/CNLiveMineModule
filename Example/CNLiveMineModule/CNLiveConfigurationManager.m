//
//  CNLiveConfigurationManager.m
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright (c) 2019 153993236@qq.com. All rights reserved.
//

#import "CNLiveConfigurationManager.h"

@implementation CNLiveConfigurationManager

/**
 * 配置
 */
+ (void)configuration{
    [self defaultConfiguration];
    [self thirdPartyConfiguration];
    
}

#pragma mark - 默认公共系统配置
/**
 * 公共系统配置
 */
+ (void)defaultConfiguration{
    [UITabBar appearance].translucent = NO;
    
    // 防止视图同时点击
    [UIView appearance].exclusiveTouch = YES;
    
    // 防止UITableView刷新跳动
    [UITableView appearance].estimatedRowHeight = 0;
    [UITableView appearance].estimatedSectionHeaderHeight = 0;
    [UITableView appearance].estimatedSectionFooterHeight = 0;
    
}

#pragma mark - 三方库配置
/**
 * 三方库配置
 */
+ (void)thirdPartyConfiguration{
    
    
    
}

@end
