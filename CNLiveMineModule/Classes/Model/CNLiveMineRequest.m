//
//  CNLiveMineRequest.m
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright © 2019 153993236@qq.com. All rights reserved.
//

#import "CNLiveMineRequest.h"
#import "CNLiveCategory.h"
#import "CNLiveNetworking.h"
#import "CNLiveEnvironment.h"
#import "CNUserInfoManager.h"

#import "CNLiveCollectionModel.h"

@implementation CNLiveMineRequest
// 请求用户认证
+ (void)certification:(CertificationBlock)block {
    NSDictionary *params = @{
                             @"witSid":CNUserShareModel.uid ? CNUserShareModel.uid : @""
                             };
    [CNLiveNetworking setAllowRequestDefaultArgument:YES];
    [CNLiveNetworking requestNetworkWithMethod:CNLiveRequestMethodPOST URLString:CNCheckWitnessUrl Param:params CacheType:CNLiveNetworkCacheTypeNetworkOnly CompletionBlock:^(NSURLSessionTask *requestTask, id responseObject, NSError *error) {
        if (responseObject && [responseObject isKindOfClass:[NSDictionary class]] && responseObject[@"data"] && [responseObject[@"data"] isKindOfClass:[NSDictionary class]]) {
            NSString *errorCode = [NSString stringWithFormat:@"%@", responseObject[@"errorCode"]];
            NSDictionary *data = responseObject[@"data"];
            block?block([errorCode isEqualToString:@"0"], data, error):@"";
        }else{
            block?block(NO, @{}, error):@"";

        }

    }];
    
}

+ (void)signIn:(SignInBlock)block {
    NSDictionary *params = @{@"sid":CNUserShareModel.uid};
    [CNLiveNetworking setAllowRequestDefaultArgument:YES];
    [CNLiveNetworking requestNetworkWithMethod:CNLiveRequestMethodPOST URLString:CNIntegralSignInUrl Param:params CacheType:CNLiveNetworkCacheTypeNetworkOnly CompletionBlock:^(NSURLSessionTask *requestTask, id responseObject, NSError *error) {
        if (responseObject && [responseObject isKindOfClass:[NSDictionary class]] && responseObject[@"data"] && [responseObject[@"data"] isKindOfClass:[NSDictionary class]]) {
            NSString *errorCode = [NSString stringWithFormat:@"%@", responseObject[@"errorCode"]];
            NSDictionary *data = responseObject[@"data"];
            block?block([errorCode isEqualToString:@"0"], data, error):@"";
        }else{
            block?block(NO, @{}, error):@"";

        }

    }];
}

@end
