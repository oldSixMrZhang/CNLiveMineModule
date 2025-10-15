//
//  CNLiveMineRequest.h
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright © 2019 153993236@qq.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
typedef void(^CertificationBlock)(BOOL isSuccess, NSDictionary *data, NSError *error);
typedef void(^SignInBlock)(BOOL isSuccess, NSDictionary *data, NSError *error);

@interface CNLiveMineRequest : NSObject

// 请求用户认证
+ (void)certification:(CertificationBlock)block;


// 签到
+ (void)signIn:(SignInBlock)block;

@end

NS_ASSUME_NONNULL_END
