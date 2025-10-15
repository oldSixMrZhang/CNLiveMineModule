//
//  CNLiveMineNavigationBar.m
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright © 2019 153993236@qq.com. All rights reserved.
//

#import "CNLiveMineNavigationBar.h"
#import <Masonry/Masonry.h>
#import <SDWebImage/SDWebImage.h>
#import "QMUIKit.h"
#import "CNUserInfoManager.h"
#import "CNLiveCategory.h"

#import "CNLiveUserInfoNotification.h"

@interface CNLiveMineNavigationBar ()
@property (nonatomic, strong) UIImageView *header;
@property (nonatomic, strong) UILabel *name;

@end

@implementation CNLiveMineNavigationBar
static const NSInteger margin = 10;

- (instancetype)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if(self){
        self.userInteractionEnabled = YES;
        self.backgroundColor = [UIColor clearColor];
        [CNLiveUserInfoNotification addUserInfoUpdateObserver:self selector:@selector(userInfoUpdateNotification:)];
        [self createSubViews];
        [self xw_layoutSubviews];
    }
    return self;
}

- (void)dealloc {
    NSLog(@"CNLiveMineNavigationBar -- dealloc");
    [CNLiveUserInfoNotification removeObserver:self];

}

// 实现方法
- (void)userInfoUpdateNotification:(NSNotification *)noti{
    //使用userInfo处理消息
    NSDictionary *dic = [noti userInfo];
    CNLiveUserInfoDataType type = [[dic objectForKey:@"dataType"] integerValue];
    NSString *info = [dic objectForKey:@"info"];
    if(type == CNLiveUserInfoDataTypeHeader){
        UIImage *xw_image = [self getImageWithImageName:@"default_avatar_y" bundleName:@"CNLiveMineModule" targetClass:[self class]];
        [_header sd_setImageWithURL:[NSURL URLWithString:info] placeholderImage:xw_image];

    }else if(type == CNLiveUserInfoDataTypeNickname){
        _name.text = info;

    }
    [self xw_layoutSubviews];
}

- (void)createSubViews {
    [self addSubview:self.header];
    [self addSubview:self.name];
}

- (void)xw_layoutSubviews{
    NSDictionary *dic = @{NSFontAttributeName:[UIFont systemFontOfSize:14]};
    CGFloat width = [CNUserShareModel.nickname boundingRectWithSize:CGSizeMake(0, 0) options:NSStringDrawingUsesLineFragmentOrigin |  NSStringDrawingUsesFontLeading attributes:dic context:nil].size.width+margin;
    if(width >= SCREEN_WIDTH){
        width = SCREEN_WIDTH-50;
    }
    [_name mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.mas_left).with.offset((SCREEN_WIDTH-width)/2.0+30);
        make.right.mas_lessThanOrEqualTo(self.mas_right).with.offset(-margin);
        make.top.equalTo(self.mas_top).with.offset(StatusBarHeight);
        make.bottom.equalTo(self.mas_bottom).with.offset(-0);
        make.width.offset(width);

    }];
    
    [_header mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.name.mas_left).with.offset(-margin);
        make.top.equalTo(self.mas_top).with.offset((NavigationBarHeight-30)/2.0+StatusBarHeight);
        make.width.height.offset(30);
       
    }];
}
/*
 // Only override drawRect: if you perform custom drawing.
 // An empty implementation adversely affects performance during animation.
 - (void)drawRect:(CGRect)rect {
 // Drawing code
 }
 */

#pragma mark - 懒加载
- (UIImageView *)header {
    if (!_header) {
        _header = [[UIImageView alloc] init];
        _header.userInteractionEnabled = YES;
        _header.layer.masksToBounds = YES;
        _header.layer.cornerRadius = 15;
        UIImage *xw_image = [self getImageWithImageName:@"default_avatar_y" bundleName:@"CNLiveMineModule" targetClass:[CNLiveMineNavigationBar class]];
        [_header sd_setImageWithURL:[NSURL URLWithString:CNUserShareModel.faceUrl] placeholderImage:xw_image];

    }
    return _header;
}

- (UILabel *)name {
    if (!_name) {
        _name = [[UILabel alloc] init];
        _name.userInteractionEnabled = YES;
        _name.numberOfLines = 1;
        _name.lineBreakMode = NSLineBreakByTruncatingTail;
        _name.textColor = [UIColor whiteColor];
        _name.font = [UIFont systemFontOfSize:14];
        _name.text = CNUserShareModel.nickname;
    }
    return _name;
}

@end
