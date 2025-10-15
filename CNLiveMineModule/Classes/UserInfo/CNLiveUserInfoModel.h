//
//  CNLiveMineController.m
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright (c) 2019 153993236@qq.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, CNLiveUserInfoLayoutType) {
    CNLiveUserInfoLayoutTypeDefault          = 0,
    CNLiveUserInfoLayoutTypeText             = 1,
    CNLiveUserInfoLayoutTypeImage            = 2
};

typedef NS_ENUM(NSInteger, CNLiveUserInfoDataType) {
    CNLiveUserInfoDataTypeNickname          = 0,
    CNLiveUserInfoDataTypeHeader            = 1,
    CNLiveUserInfoDataTypeGender            = 2,
    CNLiveUserInfoDataTypeCode              = 3,
    CNLiveUserInfoDataTypeAddress           = 4,
    CNLiveUserInfoDataTypeIntroduction      = 5

};


@interface CNLiveUserInfoModel : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *info;
@property (nonatomic, copy) NSString *layout;
@property (nonatomic, copy) NSString *data;

@property (nonatomic, assign) CNLiveUserInfoLayoutType layoutType;
@property (nonatomic, assign) CNLiveUserInfoDataType dataType;

@property (nonatomic, assign) CGFloat height;
@property (nonatomic, assign) CGFloat lineHeight;

@end

NS_ASSUME_NONNULL_END
