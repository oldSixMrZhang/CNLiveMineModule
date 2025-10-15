//
//  CNLiveMineButtonCell.h
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright © 2019 153993236@qq.com. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class CNLiveMineButtonModel;

static NSString * const kCNLiveMineButtonCell = @"CNLiveMineButtonCell";

@interface CNLiveMineButtonCell : UICollectionViewCell
@property (nonatomic, strong) CNLiveMineButtonModel *model;

@end

NS_ASSUME_NONNULL_END
