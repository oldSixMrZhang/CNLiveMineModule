//
//  CNLiveMineModel.m
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright © 2019 153993236@qq.com. All rights reserved.
//

#import "CNLiveMineModel.h"

@implementation CNLiveMineModel
static const NSInteger margin = 10;
+ (NSDictionary *)mj_objectClassInArray{
    return @{
             @"buttons" : @"CNLiveMineButtonModel"
             };
}

- (void)editModel:(BOOL)showMapTool{
    if ([self.style isEqualToString:@"2"]) {
        NSMutableArray *array = [NSMutableArray arrayWithArray:self.buttons];
        if (!showMapTool) {
            [array removeLastObject];
            self.buttons = [NSArray arrayWithArray:array];
        }
    }
}

- (CNLiveMineCellType)type{
    if([self.style isEqualToString:@"1"]){
        return CNLiveMineCellTypeOrder;
    }
    else if([self.style isEqualToString:@"2"]){
        return CNLiveMineCellTypeTool;
        
    }
    else if([self.style isEqualToString:@"3"]){
        return CNLiveMineCellTypeGoods;
        
    }
    else if([self.style isEqualToString:@"4"]){
        return CNLiveMineCellTypeSports;
        
    }
    return CNLiveMineCellTypeOrder;
}

- (CGFloat)height{
    //订单
    if(self.type == CNLiveMineCellTypeOrder){
        return 2*margin+self.titleHeight+ceilf(self.buttons.count/5.0)*(self.itemHeight+margin);
    }
    //工具
    else if(self.type == CNLiveMineCellTypeTool){
        return 2*margin+self.titleHeight+ceilf(self.buttons.count/4.0)*(self.itemHeight+margin);

    }
    //商品
    else if(self.type == CNLiveMineCellTypeGoods){
        // 电票的高度  80
        return 2*margin+self.titleHeight+self.itemHeight+margin;
        
    }
    //大众体育
    else if(self.type == CNLiveMineCellTypeSports){
        return 2*margin+self.titleHeight+ceilf(self.buttons.count/4.0)*(self.itemHeight+margin);
        
    }
    return 0.0000001f;
}

@end

@implementation CNLiveMineButtonModel


@end
