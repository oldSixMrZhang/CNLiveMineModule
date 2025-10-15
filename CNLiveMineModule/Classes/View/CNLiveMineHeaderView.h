//
//  CNLiveMineHeaderView.h
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright © 2019 153993236@qq.com. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
typedef NS_ENUM(NSInteger, CNLiveMineHeaderViewType) {
    CNLiveMineHeaderViewTypeUerInfo        = 0,
    CNLiveMineHeaderViewTypeCode           = 1,
    CNLiveMineHeaderViewTypeWintess        = 2,
    CNLiveMineHeaderViewTypeSign           = 3

};
@class CNLiveMineHeaderView;

@protocol CNLiveMineHeaderViewDelegate <NSObject>
@optional
- (void)headerView:(CNLiveMineHeaderView *)headerView pushToController:(CNLiveMineHeaderViewType)type;

@end
@interface CNLiveMineHeaderView : UIView
@property (nonatomic, weak) id<CNLiveMineHeaderViewDelegate> delegate;
@property (nonatomic, assign) BOOL interactionEnabled;
@property (nonatomic, assign) BOOL isRefresh;

@property (nonatomic, strong) NSArray *certificationImages;

- (void)layoutSubviews;

@end

NS_ASSUME_NONNULL_END
