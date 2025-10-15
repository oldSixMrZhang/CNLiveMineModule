//
//  CNLiveMineController.m
//  CNLiveMineModule
//
//  Created by 153993236@qq.com on 11/12/2019.
//  Copyright (c) 2019 153993236@qq.com. All rights reserved.
//

#import "CNLiveInfoUpdateController.h"
#import "QMUIKit.h"
#import <SDWebImage/SDWebImage.h>
#import <Masonry/Masonry.h>

#import <AVFoundation/AVCaptureDevice.h>
#import <AVFoundation/AVMediaFormat.h>
#import "XFCameraController.h"
#import "TZImagePickerController.h"
#import "CNUserInfoManager.h"
#import <CNLiveUserSystemSDK/CNLiveUserSystemCenter.h>
#import <CNLiveUserSystemSDK/CNLiveUserSystemTypeDef.h>
#import "NSString+CNLiveExtension.h"
#import "NSDictionary+Safety.h"
#import "UIImage+Common.h"
#import "CNLiveManager.h"
#import "TIMAdapter.h"
#import "CommonLibrary.h"

#import "CNLiveAddScoreManager.h"
#import "CNLiveGoldWhereaboutsView.h"
#import "CNLiveCategory.h"
#import "CNLiveNavigationBar.h"

//#import "CNLiveUserInfoModel.h"
#import "CNLiveUserInfoNotification.h"

#import "CNLiveInfoUpdateCell.h"

@interface CNLiveInfoUpdateController ()<UITextFieldDelegate,UITextViewDelegate,QMUIAlertControllerDelegate,UIImagePickerControllerDelegate,UINavigationControllerDelegate,TZImagePickerControllerDelegate,UITableViewDelegate,UITableViewDataSource>{
    UIImage *_image;
}
@property (nonatomic, strong) CNLiveNavigationBar *navigationBar;
@property (nonatomic, strong) CNLiveUserInfoModel *model;

@property (nonatomic, strong) UIView *contentView;

// 头像
@property (nonatomic, strong) UIImageView *imageView;

// 昵称/地址
@property (nonatomic, strong) UITextField *textField;

// 个性签名
@property (nonatomic, strong) UITextView *textView;
@property (nonatomic, strong) UILabel *textNum;

// 性别
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSString *gender;

@end

@implementation CNLiveInfoUpdateController

#define _locMaxLength 12
#define _nickMaxLength 20
#define MAX_LIMIT_NUMS 30

static const NSInteger margin = 15;
static const CGFloat timeValue = 1.5;

#pragma mark - 初始化方法
- (instancetype)initWithModel:(CNLiveUserInfoModel *)model{
    self = [super init];
    if (self) {
        self.model = model;
        self.gender = CNUserShareModel.gender;
    }
    return self;
}

#pragma mark - 生命周期
- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    self.navigationController.navigationBarHidden = YES;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:244.0/255.0 green:244.0/255.0 blue:244.0/255.0 alpha:1.0];
    if (@available(iOS 11, *)) {
    }
    else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:self.navigationBar];
    [self.view addSubview:self.contentView];
}

#pragma mark - UITextFieldDelegate
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    self.navigationBar.right.userInteractionEnabled = YES;
    self.navigationBar.right.backgroundColor = [UIColor colorWithRed:35/255.0 green:212/255.0 blue:30/255.0 alpha:1.0];
    NSInteger maxLength = (self.model.dataType == CNLiveUserInfoDataTypeNickname) ? _nickMaxLength : _locMaxLength;
    if (range.location >= maxLength) {
        textField.text = [textField.text substringToIndex:maxLength];
        return NO;
    }
    return YES;
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    switch (self.model.dataType) {
        case CNLiveUserInfoDataTypeNickname:
        {
            [self requestUpdateUserNickname];
        }
            break;
        case CNLiveUserInfoDataTypeAddress:
        {
            [self requestUpdateUserAddress];
        }
            break;
            
        default:
            break;
    }
    return YES;
}

#pragma mark - UITextViewDelegate
- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    self.navigationBar.right.userInteractionEnabled = YES;
    self.navigationBar.right.backgroundColor = [UIColor colorWithRed:35/255.0 green:212/255.0 blue:30/255.0 alpha:1.0];

    if([text length] != 0) {
        NSLog(@"增");
        if ([[text removeNewLine] length] == 0) { //换行
            return NO;
        }
    }
    else {
        NSLog(@"删");
        return YES;
    }
    NSLog(@"%lu",(unsigned long)textView.text.length);
    
    UITextRange *selectedRange = [textView markedTextRange]; //获取高亮部分
    UITextPosition *pos = [textView positionFromPosition:selectedRange.start offset:0];
    NSString *selectedtext = [textView textInRange:selectedRange]; //获取高亮部分内容
    
    //如果有高亮且当前字数开始位置小于最大限制时允许输入
    if (selectedRange && pos) {
        NSInteger startOffset = [textView offsetFromPosition:textView.beginningOfDocument toPosition:selectedRange.start];
        NSInteger endOffset = [textView offsetFromPosition:textView.beginningOfDocument toPosition:selectedRange.end];
        NSRange offsetRange = NSMakeRange(startOffset, endOffset - startOffset);
        
        if (offsetRange.location < MAX_LIMIT_NUMS && offsetRange.location+selectedtext.length <= MAX_LIMIT_NUMS && offsetRange.location+text.length <= MAX_LIMIT_NUMS) {
            return YES;
        }
        else {
            return NO;
        }
    }
    
    NSString *comcatstr = [textView.text stringByReplacingCharactersInRange:range withString:text];//拼上
    NSInteger caninputlen = MAX_LIMIT_NUMS - comcatstr.length;//最大减全拼上(拼后剩/超)
    if (caninputlen >= 0) {
        return YES;
    }
    else {
        NSInteger len = text.length + caninputlen; //原本剩余的空间
        //防止当text.length + caninputlen < 0时，使得rg.length为一个非法最大正数出错
        NSRange rg = {0,MAX(len,0)};
        
        if (rg.length > 0) {
            NSString *s = @"";//正确待拼text
            //判断是否只普通的字符或asc码(对于中文和表情返回NO)
            BOOL asc = [text canBeConvertedToEncoding:NSASCIIStringEncoding];
            if (asc) {
                s = [text substringWithRange:rg];//因为是ascii码直接取就可以了不会错
            }
            else {
                __block NSInteger idx = 0;
                __block NSString  *trimString = @"";//截取出的字串
                //使用字符串遍历，这个方法能准确知道每个emoji是占一个unicode还是两个
                [text enumerateSubstringsInRange:NSMakeRange(0, [text length])
                                         options:NSStringEnumerationByComposedCharacterSequences
                                      usingBlock: ^(NSString* substring, NSRange substringRange, NSRange enclosingRange, BOOL* stop) {
                                          
                                          NSInteger steplen = substring.length;
                                          if (steplen>rg.length) {
                                              *stop = YES; //取出所需要就break，提高效率
                                              return ;
                                          }
                                          if (idx >= rg.length) {
                                              *stop = YES; //取出所需要就break，提高效率
                                              return ;
                                          }
                                          
                                          trimString = [trimString stringByAppendingString:substring];
                                          idx = idx + steplen;//这里变化了，使用了字串占的长度来作为步长
                                      }];
                
                s = trimString;
            }
            //rang是指从当前光标处进行替换处理(注意如果执行此句后面返回的是YES会触发didchange事件)
            [textView setText:[textView.text stringByReplacingCharactersInRange:range withString:s]];
            //既然是超出部分截取了，哪一定是最大限制了。
            self.textNum.text = [NSString stringWithFormat:@"%d",0];
        }
        return NO;
    }

}

- (void)textViewDidChange:(UITextView *)textView{
    NSString *nsTextContent = textView.text;      //总text
    NSInteger existTextNum = nsTextContent.length; //总length
    
    if (existTextNum > MAX_LIMIT_NUMS) {
        //截取到最大位置的字符(由于超出截部分在should时被处理了所在这里这了提高效率不再判断)
        NSString *s = [nsTextContent substringToIndex:MAX_LIMIT_NUMS];
        [textView setText:s];
    }
    //不让显示负数
    self.textNum.text = [NSString stringWithFormat:@"%ld",MAX(0,MAX_LIMIT_NUMS - existTextNum)];

}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self.view endEditing:YES];
}
#pragma mark - UITableViewDataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 2;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSArray *data = @[@"男", @"女"];
    CNLiveInfoUpdateCell *cell = [tableView dequeueReusableCellWithIdentifier:kCNLiveInfoUpdateCell forIndexPath:indexPath];
    cell.text = data[indexPath.row];
    if(indexPath.row == 0){
        cell.isShow = [CNUserShareModel.gender isEqualToString:@"m"];
    }else if (indexPath.row == 1){
        cell.isShow = [CNUserShareModel.gender isEqualToString:@"f"];
    }
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 50.0;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [self.tableView qmui_clearsSelection];
    
    self.navigationBar.right.userInteractionEnabled = YES;
    self.navigationBar.right.backgroundColor = [UIColor colorWithRed:35/255.0 green:212/255.0 blue:30/255.0 alpha:1.0];

    CNLiveInfoUpdateCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    NSArray *visibleCells = [self.tableView visibleCells];
    for (CNLiveInfoUpdateCell *visibleCell in visibleCells) {
        visibleCell.isShow = NO;
    }
    cell.isShow = YES;
    
    if(indexPath.row == 0){
        self.gender = @"m";
    }else if(indexPath.row == 1){
        self.gender = @"f";
    }
    
}

- (void)didHideAlertController:(QMUIAlertController *)alertController{
    self.navigationBar.right.userInteractionEnabled = YES;

}

#pragma mark - 更新头像
// 修改头像
- (void)updateHeaderActionSheetView{
    __weak typeof(self) weakSelf = self;
    QMUIAlertAction *action1 = [QMUIAlertAction actionWithTitle:@"拍照" style:QMUIAlertActionStyleDefault handler:^(__kindof QMUIAlertController *aAlertController, QMUIAlertAction *action) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if(!strongSelf) return ;
        strongSelf.navigationBar.right.userInteractionEnabled = YES;
        __strong typeof(strongSelf) weakSelf = strongSelf;
        [CNLiveAuthorizationManager getAVAuthorizationStatus:^{
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if(!strongSelf) return ;
            XFCameraController *cameraController = [[XFCameraController alloc] init];
            cameraController.isCanShootVideo = NO;
            cameraController.modalPresentationStyle = UIModalPresentationFullScreen;
            __weak XFCameraController *weakCameraController = cameraController;
            __weak typeof(strongSelf) weakSelf = strongSelf;
            cameraController.takePhotosCompletionBlock = ^(UIImage *image, NSError *error) {
                __strong typeof(weakSelf) strongSelf = weakSelf;
                if(!strongSelf) return ;
                strongSelf->_image = image;
                [strongSelf requestUpdateUserHeader:image];
               
                dispatch_async(dispatch_get_main_queue(), ^{
                    [weakCameraController dismissViewControllerAnimated:YES completion:nil];
                });
            };
            [self presentViewController:cameraController animated:YES completion:nil];
        }];

    }];
    QMUIAlertAction *action2 = [QMUIAlertAction actionWithTitle:@"从手机相册中选择" style:QMUIAlertActionStyleDefault handler:^(__kindof QMUIAlertController *aAlertController, QMUIAlertAction *action) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if(!strongSelf) return ;
        strongSelf.navigationBar.right.userInteractionEnabled = YES;
        __strong typeof(strongSelf) weakSelf = strongSelf;
        [CNLiveAuthorizationManager getPHAuthorizationStatus:^{
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if(!strongSelf) return ;
            TZImagePickerController *picker = [[TZImagePickerController alloc] initWithMaxImagesCount:1 delegate:strongSelf];
            picker.modalPresentationStyle = UIModalPresentationFullScreen;
            picker.allowPickingVideo = NO;
            picker.allowPreview = NO;
            __weak typeof(strongSelf) weakSelf = strongSelf;
            [picker setDidFinishPickingPhotosHandle:^(NSArray<UIImage *> *photos, NSArray *assets, BOOL isSelectOriginalPhoto) {
                __strong typeof(weakSelf) strongSelf = weakSelf;
                if(!strongSelf) return ;
                strongSelf->_image = [photos firstObject];
                [strongSelf requestUpdateUserHeader:[photos firstObject]];
            }];
            [strongSelf presentViewController:picker animated:YES completion:nil];
        }];

    }];
    QMUIAlertAction *action3 = [QMUIAlertAction actionWithTitle:@"保存图片" style:QMUIAlertActionStyleDefault handler:^(__kindof QMUIAlertController *aAlertController, QMUIAlertAction *action) {
       __strong typeof(weakSelf) strongSelf = weakSelf;
       if(!strongSelf) return ;
       [CNLiveAuthorizationManager getPHAuthorizationStatus:^{
           UIImage *image = [strongSelf generateImage:strongSelf.imageView];
           [QMUITips showLoadingInView:strongSelf.view];
           [strongSelf saveImage:image];
           [QMUITips hideAllTipsInView:strongSelf.view];
       }];
       self.navigationBar.right.userInteractionEnabled = YES;

    }];
    QMUIAlertAction *cancel = [QMUIAlertAction actionWithTitle:@"取消" style:QMUIAlertActionStyleCancel handler:^(__kindof QMUIAlertController *aAlertController, QMUIAlertAction *action) {
          __strong typeof(weakSelf) strongSelf = weakSelf;
          if(!strongSelf) return ;
          self.navigationBar.right.userInteractionEnabled = YES;

      }];
           
    QMUIAlertController *alertController = [QMUIAlertController alertControllerWithTitle:@"" message:@"" preferredStyle:QMUIAlertControllerStyleActionSheet];
    alertController.delegate = self;
    [alertController addAction:action1];
    [alertController addAction:action2];
    [alertController addAction:action3];
    [alertController addAction:cancel];
    
    NSMutableDictionary *titleAttributs = [[NSMutableDictionary alloc] initWithDictionary:alertController.alertTitleAttributes];
           
    titleAttributs[NSForegroundColorAttributeName] = [UIColor colorWithRed:35/255.0 green:212/255.0 blue:30/255.0 alpha:1.0];
    
    NSMutableDictionary *cancelAttributs = [[NSMutableDictionary alloc] initWithDictionary:alertController.alertTitleAttributes];
    cancelAttributs[NSForegroundColorAttributeName] = [UIColor colorWithRed:51/255.0 green:51/255.0 blue:51/255.0 alpha:1.0];

    action1.buttonAttributes = titleAttributs;
    action2.buttonAttributes = titleAttributs;
    action3.buttonAttributes = titleAttributs;
    cancel.buttonAttributes = cancelAttributs;

    [alertController showWithAnimated:YES];
}

// 更新头像
- (void)requestUpdateUserHeader:(UIImage *)image{
    // 固定方向
    image = [image fixOrientation];
    //压缩图片质量
    image = [self reduceImage:image percent:0.5];
    [QMUITips showLoading:@"修改中" inView:self.view];

    [CNLiveUserSystemCenter uploadIconWithUid:CNUserShareModel.uid icon:image compressionQuality:0.99 success:^(id result) {
        CNUserShareModel.faceUrl = result[@"data"][@"faceUrl"];
        CNUserShareModel.bigFaceUrl = result[@"data"][@"bigFaceUrl"];
        
        [self.imageView sd_setImageWithURL:[NSURL URLWithString:CNUserShareModel.bigFaceUrl] placeholderImage:image completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
        }];
        
        [self showSucceed:CNUserShareModel.faceUrl];
        
        //增加积分
        [CNLiveAddScoreManager requestTaskId:@"update_face" contentId:@"" block:^(BOOL isSuccess, NSString *desc, NSString * _Nonnull score) {
            if(isSuccess){
                [CNLiveGoldWhereaboutsView showWithDesc:desc score:score];

            }
        }];
        
    } failure:^(NSDictionary *errorDic) {
        [self showError:errorDic[@"errorMessage"]];

    }];

}

// 压缩图片质量
- (UIImage *)reduceImage:(UIImage *)image percent:(float)percent {
    NSData *imageData = UIImageJPEGRepresentation(image, percent);
    UIImage *newImage = [UIImage imageWithData:imageData];
    return newImage;
}

// 保存图片
- (void)saveImage:(UIImage *)image{
    if(!image){
        [QMUITips showError:@"保存失败" inView:self.view hideAfterDelay:timeValue];
        return;
    }
    [[PHPhotoLibrary sharedPhotoLibrary]performChanges:^{
        [PHAssetChangeRequest creationRequestForAssetFromImage:image];
        
    } completionHandler:^(BOOL success, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (success) {
                [QMUITips showSucceed:@"保存成功" inView:self.view hideAfterDelay:timeValue];
            } else {
                [QMUITips showError:@"保存失败" inView:self.view hideAfterDelay:timeValue];
            }
        });
        
    }];
}

// UIView转UIImage
- (UIImage *)generateImage:(UIView *)view{
    // 1.开启上下文
    UIGraphicsBeginImageContextWithOptions(view.frame.size, NO, 0.0);
    // 2. 将控制器View的Layer渲染到上下文
    [view.layer renderInContext:UIGraphicsGetCurrentContext()];
    // 3.取出图片
    UIImage *newImage = UIGraphicsGetImageFromCurrentImageContext();
    // 4.结束上下文
    UIGraphicsEndImageContext();

    return newImage;
}

#pragma mark - 更新昵称
- (void)requestUpdateUserNickname{
    NSString *text = [self.textField.text trim];
    if (text.length == 0) {
        [QMUITips showError:@"没有输入名字,请重新填写" inView:self.view hideAfterDelay:timeValue];
        self.navigationBar.right.userInteractionEnabled = YES;
        return;
    }
    if ([text isEqualToString:CNUserShareModel.nickname]) {
        self.navigationBar.right.userInteractionEnabled = YES;
        [self goBack];
        return;
    }
    
    [QMUITips showLoading:@"修改中" inView:self.view];
    [CNLiveUserSystemCenter modifyUserInfoType:UserInfoTypeNickName uid:CNUserShareModel.uid modifyInfo:text success:^(id result) {
        CNUserShareModel.nickname = self.textField.text;
        [self showSucceed:CNUserShareModel.nickname];

        //增加积分
        [CNLiveAddScoreManager requestTaskId:@"update_nick" contentId:@"" block:^(BOOL isSuccess, NSString *desc, NSString * _Nonnull score) {
            if(isSuccess){
                [CNLiveGoldWhereaboutsView showWithDesc:desc score:score];
            }
        }];
        
    } failure:^(NSDictionary *errorDic) {
        [self showError:errorDic[@"errorMessage"]];

    }];

}

#pragma mark - 更新性别
- (void)requestUpdateUserGender{
    if ([self.gender isEqualToString:CNUserShareModel.gender]) {
        self.navigationBar.right.userInteractionEnabled = YES;
        [self goBack];
        return;
    }
    [QMUITips showLoading:@"修改中" inView:self.view];
    [CNLiveUserSystemCenter modifyUserInfoType:UserInfoTypeGender uid:CNUserShareModel.uid modifyInfo:self.gender success:^(id result) {
        CNUserShareModel.gender = self.gender;
        [self showSucceed:CNUserShareModel.gender];

    } failure:^(NSDictionary *errorDic) {
        [self showError:errorDic[@"errorMessage"]];

    }];

}

#pragma mark - 更新地区
- (void)requestUpdateUserAddress{
    NSString *text = [self.textField.text trim];
    if (text.length == 0) {
        [QMUITips showError:@"请填写您的位置" inView:self.view hideAfterDelay:timeValue];
        self.navigationBar.right.userInteractionEnabled = YES;
        return;
    }
    if ([text isEqualToString:CNUserShareModel.location]) {
        self.navigationBar.right.userInteractionEnabled = YES;
        [self goBack];
        return;
    }
    
    [QMUITips showLoading:@"修改中" inView:self.view];
    [CNLiveUserSystemCenter modifyUserInfoType:UserInfoTypeLocation uid:CNUserShareModel.uid modifyInfo:text success:^(id result) {
        CNUserShareModel.location = self.textField.text;
        [self showSucceed:CNUserShareModel.location];
        
    } failure:^(NSDictionary *errorDic) {
        [self showError:errorDic[@"errorMessage"]];

    }];

}

#pragma mark - 更新个性签名
- (void)requestUpdateUserIntroduction {
    BOOL isNil = [[self.textView.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]]length] == 0;
    
    if ([self.textView.text isEqualToString:CNUserShareModel.signature]) {
        self.navigationBar.right.userInteractionEnabled = YES;
        [self goBack];
    }
    
    // 签名不可以为空
    NSString *signature;
    if (isNil) {
        signature = @"";
    } else {
        signature = [self.textView.text qmui_trim];
    }
    
    NSDictionary *dic = [NSDictionary dictionaryWithObjectsAndKeys:signature,@"userSign", nil];
    NSString *updateSign = CNLiveNSDictionaryDicToJson(dic);
    
    [QMUITips showLoading:@"修改中" inView:self.view];
    [CNLiveUserSystemCenter updateOtherInfoWithUid:CNUserShareModel.uid extInfo:updateSign success:^(id result) {
        CNUserShareModel.signature = signature;
        [self showSucceed:CNUserShareModel.signature];
          
    } failure:^(NSDictionary *errorDic) {
        [self showError:errorDic[@"errorMessage"]];

    }];

}

#pragma mark - 更新提示
- (void)showSucceed:(NSString *)info{
    [CNLiveUserInfoNotification postUserInfoUpdateNotificationType:self.model.dataType info:info];

    [[IMAPlatform sharedInstance].host asyncProfile];
    [QMUITips hideAllToastInView:self.view animated:YES];
    self.navigationBar.right.userInteractionEnabled = YES;
    [QMUITips showSucceed:@"修改成功" inView:self.view];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(timeValue * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [QMUITips hideAllToastInView:self.view animated:YES];
        [self goBack];
    });
    
}
- (void)showError:(NSString *)text{
    self.navigationBar.right.userInteractionEnabled = YES;
    [QMUITips hideAllToastInView:self.view animated:YES];
    [QMUITips showError:text inView:self.view hideAfterDelay:timeValue];
}

#pragma mark - 懒加载
- (CNLiveNavigationBar *)navigationBar {
    if (!_navigationBar) {
        _navigationBar = [CNLiveNavigationBar navigationBar];
        _navigationBar.title.text = @"个人资料";
        switch (self.model.dataType) {
            case CNLiveUserInfoDataTypeHeader:
            {
                UIImage *xw_image = [self getImageWithImageName:@"cnlive_black_more" bundleName:@"CNLiveCustomControl" targetClass:[CNLiveNavigationBar class]];
                _navigationBar.rightImage = xw_image;
            }
                break;
            default:
            {
                _navigationBar.rightTitle = @"完成";
                _navigationBar.right.frame = CGRectMake(SCREEN_WIDTH-45-15, StatusBarHeight+10, 45, 24);
                [_navigationBar.right setContentHorizontalAlignment:UIControlContentHorizontalAlignmentCenter];
                _navigationBar.right.backgroundColor = [UIColor lightGrayColor];
                _navigationBar.right.userInteractionEnabled = NO;
                _navigationBar.right.titleLabel.font = [UIFont boldSystemFontOfSize:13];
                [_navigationBar.right setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
                _navigationBar.right.adjustsImageWhenHighlighted = NO;
                _navigationBar.right.layer.masksToBounds = YES;
                _navigationBar.right.layer.cornerRadius = 5;
          
            }
                break;
        }
        
        __weak typeof(self) weakSelf = self;
        _navigationBar.onClickLeftButton = ^{
            [weakSelf goBack];
        };
        _navigationBar.onClickRightButton = ^{
            [self.textField resignFirstResponder];
            [self.textView resignFirstResponder];

            switch (self.model.dataType) {
                case CNLiveUserInfoDataTypeHeader://头像
                {
                    [self updateHeaderActionSheetView];
                }
                    break;
                case CNLiveUserInfoDataTypeNickname://昵称
                {
                    [self requestUpdateUserNickname];
                }
                    break;
                case CNLiveUserInfoDataTypeGender://昵称
                {
                    [self requestUpdateUserGender];
                }
                    break;
                case CNLiveUserInfoDataTypeAddress://地区
                {
                    [self requestUpdateUserAddress];
                }
                    break;
                case CNLiveUserInfoDataTypeIntroduction://简介
                {
                    [self requestUpdateUserIntroduction];
                }
                    break;
                    
                default:
                    break;
            }
              
        };
    }
    return _navigationBar;
}

- (UIView *)contentView{
    if(!_contentView){
        _contentView = [[UIView alloc] initWithFrame:CGRectMake(0, NavigationContentTop+margin, SCREEN_WIDTH, 50)];
        _contentView.backgroundColor = [UIColor whiteColor];
        switch (self.model.dataType) {
            case CNLiveUserInfoDataTypeHeader:
            {
                self.view.backgroundColor = [UIColor blackColor];
                _contentView.backgroundColor = [UIColor blackColor];

                self.navigationBar.title.text = @"个人头像";
                [self.view addSubview:self.imageView];

            }
                break;
            case CNLiveUserInfoDataTypeNickname:
            {
                self.navigationBar.title.text = @"设置昵称";
                
                [_contentView addSubview:self.textField];
                self.textField.placeholder = @"请输入昵称";

                self.textField.text = self.model.info;
            }
                break;
            case CNLiveUserInfoDataTypeAddress:
            {
                self.navigationBar.title.text = @"设置地区";
                
                [_contentView addSubview:self.textField];
                self.textField.placeholder = @"请输入你所在的地区";

                self.textField.text = self.model.info;
            }
                break;
            case CNLiveUserInfoDataTypeGender:
            {
                self.navigationBar.title.text = @"设置性别";
                [self.navigationBar.left setTitle:@"取消" forState:UIControlStateNormal];
                [self.navigationBar.left setTitleColor:[UIColor colorWithRed:30/255.0 green:30/255.0 blue:30/255.0 alpha:1.0] forState:UIControlStateNormal];
                [self.navigationBar.left setImage:nil forState:UIControlStateNormal];
                _contentView.frame = CGRectMake(0, NavigationContentTop+margin, SCREEN_WIDTH, 100);
                [_contentView addSubview:self.tableView];
            }
                break;
            case CNLiveUserInfoDataTypeIntroduction:
            {
                self.navigationBar.title.text = @"设置个性签名";

                _contentView.frame = CGRectMake(0, NavigationContentTop+margin, SCREEN_WIDTH, 120);
                [_contentView addSubview:self.textView];
                self.textView.text = self.model.info;
                self.textNum.text = [NSString stringWithFormat:@"%lu",MAX(0,MAX_LIMIT_NUMS - self.textView.text.length)];

                [_contentView addSubview:self.textNum];
                [self.textNum mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.right.equalTo(self.textView);
                    make.bottom.equalTo(self.textView).offset(-margin);
                }];
            }
                break;
            default:
            {
                
            }
                break;
        }
        
    }
    return _contentView;
    
}

- (UIImageView *)imageView{
    if(!_imageView){
        _imageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_WIDTH)];
        _imageView.center = self.view.center;
        UIImage *xw_image = [self getImageWithImageName:@"default_avatar_f" bundleName:@"CNLiveMineModule" targetClass:[CNLiveInfoUpdateController class]];
        [_imageView sd_setImageWithURL:[NSURL URLWithString:CNUserShareModel.bigFaceUrl?CNUserShareModel.bigFaceUrl:CNUserShareModel.faceUrl] placeholderImage:xw_image];
    }
    return _imageView;
}

- (UITextField *)textField{
    if(!_textField){
        _textField = [[UITextField alloc] initWithFrame:CGRectMake(margin, 0, SCREEN_WIDTH-2*margin, 50)];
        _textField.delegate = self;
        _textField.backgroundColor = [UIColor whiteColor];// 设置背景颜色
        _textField.textColor = [UIColor blackColor];      // 设置文字的颜色
        _textField.clearsOnBeginEditing = YES;            // 当第二次输入的时候，清空上一次的内容
        _textField.font = [UIFont systemFontOfSize:15.0f];
        _textField.clearButtonMode = UITextFieldViewModeWhileEditing; // 编辑的时候会显示出删除全部的小X
        _textField.clearButtonMode = UITextFieldViewModeAlways;
        _textField.backgroundColor = [UIColor whiteColor];
        //设置显示模式为永远显示(默认不显示)
        _textField.leftViewMode = UITextFieldViewModeAlways;
        _textField.returnKeyType = UIReturnKeyDone;
        _textField.delegate = self;
    }
    return _textField;
}

- (UITextView *)textView{
    if(!_textView){
        _textView = [[UITextView alloc] initWithFrame:CGRectMake(margin, 0, SCREEN_WIDTH-2*margin, 120)];
        _textView.delegate = self;
        _textView.backgroundColor = [UIColor whiteColor];// 设置背景颜色
        _textView.textColor = [UIColor blackColor];      // 设置文字的颜色
        _textView.font = [UIFont systemFontOfSize:16.0f];
    }
    return _textView;
}

- (UILabel *)textNum {
    if (!_textNum) {
        _textNum = [[UILabel alloc] init];
        _textNum.textColor = [UIColor colorWithRed:206/255.0 green:206/255.0 blue:206/255.0 alpha:1.0];
        _textNum.font = [UIFont systemFontOfSize:16];
        _textNum.text = @"30";
    }
    return _textNum;
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 100) style:UITableViewStylePlain];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.showsHorizontalScrollIndicator = NO;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        [_tableView registerClass:[CNLiveInfoUpdateCell class] forCellReuseIdentifier:kCNLiveInfoUpdateCell];
        _tableView.backgroundColor = [UIColor colorWithRed:242/255.0 green:242/255.0 blue:242/255.0 alpha:1.0];
    }
    return _tableView;
}

#pragma mark - 响应方法
- (void)goBack {
    [self.textField resignFirstResponder];
    [self.textView resignFirstResponder];

    if (self.presentingViewController != nil) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
    else {
        [self.navigationController popViewControllerAnimated:YES];
    }
}

@end
