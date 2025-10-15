//
//  CNLiveConfigurationManager.h
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright (c) 2019 153993236@qq.com. All rights reserved.
//

/**
 * 配置管理类
 * 1.配置公共系统
 * 2.配置三方库
 */

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN

@interface CNLiveConfigurationManager : NSObject

/**
 * 配置
 */
+ (void)configuration;

/**
 * 公共系统配置
 */
+ (void)defaultConfiguration;

/**
 * 三方库配置
 */
+ (void)thirdPartyConfiguration;

@end

NS_ASSUME_NONNULL_END
