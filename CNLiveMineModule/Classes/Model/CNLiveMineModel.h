//
//  CNLiveMineModel.h
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright © 2019 153993236@qq.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
typedef NS_ENUM(NSInteger, CNLiveMineCellType) {
    CNLiveMineCellTypeOrder        = 0,
    CNLiveMineCellTypeTool         = 1,
    CNLiveMineCellTypeGoods        = 2,
    CNLiveMineCellTypeSports       = 3
    
};

@interface CNLiveMineButtonModel : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *image;

@end

@interface CNLiveMineModel : NSObject
@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy) NSString *pic;

@property (nonatomic, copy) NSString *style;

@property (nonatomic, strong) NSArray *buttons;

@property (nonatomic, assign) CNLiveMineCellType type;

@property (nonatomic, assign) CGFloat height;
// title的高度
@property (nonatomic, assign) CGFloat titleHeight;
// UICollectionView一个item的高度
@property (nonatomic, assign) CGFloat itemHeight;
@property (nonatomic, assign) CGFloat margin;

// 是否显示路径工具
- (void)editModel:(BOOL)showMapTool;

@end

NS_ASSUME_NONNULL_END
