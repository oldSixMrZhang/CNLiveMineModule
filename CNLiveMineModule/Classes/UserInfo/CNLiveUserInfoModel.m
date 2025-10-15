//
//  CNLiveMineController.m
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright (c) 2019 153993236@qq.com. All rights reserved.
//

#import "CNLiveUserInfoModel.h"

@implementation CNLiveUserInfoModel
- (CNLiveUserInfoLayoutType)layoutType{
    if([self.layout isEqualToString:@"0"]){
        return CNLiveUserInfoLayoutTypeDefault;
    }
    else if([self.layout isEqualToString:@"1"]){
        return CNLiveUserInfoLayoutTypeText;
        
    }
    else if([self.layout isEqualToString:@"2"]){
        return CNLiveUserInfoLayoutTypeImage;
        
    }
    return CNLiveUserInfoLayoutTypeDefault;
}

- (CNLiveUserInfoDataType)dataType{
    if([self.data isEqualToString:@"0"]){
        return CNLiveUserInfoDataTypeHeader;
    }
    else if([self.data isEqualToString:@"1"]){
        return CNLiveUserInfoDataTypeNickname;
        
    }
    else if([self.data isEqualToString:@"2"]){
        return CNLiveUserInfoDataTypeGender;

    }
    else if([self.data isEqualToString:@"3"]){
        return CNLiveUserInfoDataTypeCode;

    }
    else if([self.data isEqualToString:@"4"]){
        return CNLiveUserInfoDataTypeAddress;

    }
    else if([self.data isEqualToString:@"5"]){
        return CNLiveUserInfoDataTypeIntroduction;

    }
    return CNLiveUserInfoDataTypeNickname;
}

@end
