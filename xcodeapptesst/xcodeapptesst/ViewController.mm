//
//  ViewController.mm
//  xcodeapptesst
//
//  Created by Đỗ Thành on 02/12/2024.
//  Remake UI Noel Edition by mqandzvcl
//

#import "ViewController.h"
#import "mahoa.h"
#import "MBProgressHUD.h"
#import <WebKit/WebKit.h>
#import <QuartzCore/QuartzCore.h>
#import <CommonCrypto/CommonDigest.h>

static inline UIColor *RGBColor(CGFloat r, CGFloat g, CGFloat b, CGFloat a) {
    return [UIColor colorWithRed:r / 255.0 green:g / 255.0 blue:b / 255.0 alpha:a];
}

@interface ViewController () <UITextFieldDelegate>
@property (strong, nonatomic) UILabel *brandLabel;
@property (strong, nonatomic) UITextField *phoneTextField;
@property (strong, nonatomic) UIButton *eyeButton;
@property (strong, nonatomic) UIButton *runButton;
@property (strong, nonatomic) UILabel *footerLabel;
@property (strong, nonatomic) UISwitch *loopSwitch;
@property (strong, nonatomic) UILabel *successLabel;
@property (strong, nonatomic) UITextView *logTextView;
@property (nonatomic, strong) MBProgressHUD *currentHUD;
@property (nonatomic) BOOL isPhoneVisible;
@property (nonatomic) BOOL isLooping;
@property (nonatomic) NSTimer *loopTimer;

// Giao dien Giang sinh & hieu ung dong
@property (strong, nonatomic) CAGradientLayer *bgGradientLayer;
@property (strong, nonatomic) UIView *bokehView;
@property (strong, nonatomic) UIView *lightsView;
@property (strong, nonatomic) CAShapeLayer *wireLayer;
@property (strong, nonatomic) NSMutableArray<CALayer *> *bulbLayers;
@property (strong, nonatomic) UIView *snowView;
@property (strong, nonatomic) CAEmitterLayer *snowEmitter;

@property (strong, nonatomic) UIScrollView *scrollView;
@property (strong, nonatomic) UIView *contentView;
@property (strong, nonatomic) UILabel *subtitleLabel;
@property (strong, nonatomic) UIView *infoCardView;
@property (strong, nonatomic) UILabel *headerInfoLabel;
@property (strong, nonatomic) UIView *divider1;
@property (strong, nonatomic) UILabel *descLabel;
@property (strong, nonatomic) UIView *divider2;
@property (strong, nonatomic) UILabel *donateLabel;
@property (strong, nonatomic) UIView *festiveCornerView;

@property (strong, nonatomic) UIView *logContainerView;
@property (strong, nonatomic) UILabel *logHeaderLabel;
@property (strong, nonatomic) UIButton *clearLogButton;
@property (strong, nonatomic) UIView *footerPillView;
@property (nonatomic) CGFloat lastLayoutWidth;
@property (atomic) BOOL isAdminNumberLocked;
@end

static NSString * const kAdminBlockSalt = @"d43f0e4d8a6a2d27133b4491e409f4b2";

@implementation ViewController

- (UIStatusBarStyle)preferredStatusBarStyle {
    return UIStatusBarStyleLightContent;
}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.view.backgroundColor = RGBColor(45, 7, 14, 1.0);
    self.bulbLayers = [NSMutableArray array];
    self.lastLayoutWidth = 0;
    self.isAdminNumberLocked = NO;

    // 1. Nen gradient do do am ap
    self.bgGradientLayer = [CAGradientLayer layer];
    self.bgGradientLayer.colors = @[
        (id)RGBColor(45, 7, 14, 1.0).CGColor,
        (id)RGBColor(92, 14, 27, 1.0).CGColor,
        (id)RGBColor(38, 6, 12, 1.0).CGColor
    ];
    self.bgGradientLayer.locations = @[@0.0, @0.5, @1.0];
    self.bgGradientLayer.startPoint = CGPointMake(0.5, 0.0);
    self.bgGradientLayer.endPoint = CGPointMake(0.5, 1.0);
    [self.view.layer insertSublayer:self.bgGradientLayer atIndex:0];

    // 2. Anh sang bokeh am ap nen sau
    self.bokehView = [[UIView alloc] initWithFrame:self.view.bounds];
    self.bokehView.userInteractionEnabled = NO;
    [self.view addSubview:self.bokehView];

    // 2b. Tuyet roi nhe phia sau giao dien (khong che chu, khong chan cam ung)
    self.snowView = [[UIView alloc] initWithFrame:self.view.bounds];
    self.snowView.userInteractionEnabled = NO;
    [self.view addSubview:self.snowView];
    [self setupSnowfall];

    // 3. ScrollView de dam bao khong cat / chong lan tren moi kich thuoc man hinh
    self.scrollView = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    self.scrollView.showsVerticalScrollIndicator = NO;
    self.scrollView.alwaysBounceVertical = NO;
    self.scrollView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [self.view addSubview:self.scrollView];

    self.contentView = [[UIView alloc] initWithFrame:self.view.bounds];
    [self.scrollView addSubview:self.contentView];

    // 4. Day den nhap nhay phia tren
    self.lightsView = [[UIView alloc] initWithFrame:CGRectZero];
    self.lightsView.userInteractionEnabled = NO;
    [self.view addSubview:self.lightsView];

    self.wireLayer = [CAShapeLayer layer];
    self.wireLayer.fillColor = [UIColor clearColor].CGColor;
    self.wireLayer.strokeColor = RGBColor(210, 195, 165, 0.55).CGColor;
    self.wireLayer.lineWidth = 1.6;
    [self.lightsView.layer addSublayer:self.wireLayer];

    // 5. Tieu de: mqandzvcl (khong icon tuyet hay cay thong)
    self.brandLabel = [[UILabel alloc] init];
    self.brandLabel.text = NSSENCRYPT("mqandzvcl");
    self.brandLabel.textAlignment = NSTextAlignmentCenter;
    self.brandLabel.font = [UIFont systemFontOfSize:29 weight:UIFontWeightBold];
    self.brandLabel.textColor = RGBColor(255, 236, 175, 1.0);
    self.brandLabel.layer.shadowColor = RGBColor(255, 190, 60, 1.0).CGColor;
    self.brandLabel.layer.shadowOpacity = 0.65;
    self.brandLabel.layer.shadowOffset = CGSizeZero;
    self.brandLabel.layer.shadowRadius = 10.0;
    [self.contentView addSubview:self.brandLabel];

    self.subtitleLabel = [[UILabel alloc] init];
    self.subtitleLabel.textAlignment = NSTextAlignmentCenter;
    NSMutableAttributedString *subAttr = [[NSMutableAttributedString alloc] initWithString:@"MERRY CHRISTMAS EDITION"
                                                                                attributes:@{
                                                                                    NSFontAttributeName: [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold],
                                                                                    NSForegroundColorAttributeName: RGBColor(255, 208, 128, 0.90),
                                                                                    NSKernAttributeName: @1.6
                                                                                }];
    self.subtitleLabel.attributedText = subAttr;
    [self.contentView addSubview:self.subtitleLabel];

    // 6. O nhap so dien thoai
    self.phoneTextField = [[UITextField alloc] init];
    self.phoneTextField.borderStyle = UITextBorderStyleNone;
    self.phoneTextField.backgroundColor = RGBColor(255, 250, 245, 0.97);
    self.phoneTextField.textColor = RGBColor(45, 12, 18, 1.0);
    self.phoneTextField.layer.cornerRadius = 13;
    self.phoneTextField.layer.masksToBounds = YES;
    self.phoneTextField.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    self.phoneTextField.textAlignment = NSTextAlignmentCenter;
    self.phoneTextField.delegate = self;
    self.phoneTextField.keyboardType = UIKeyboardTypeNumberPad;
    self.phoneTextField.secureTextEntry = YES;
    self.isPhoneVisible = NO;
    self.phoneTextField.layer.borderColor = RGBColor(245, 195, 70, 1.0).CGColor;
    self.phoneTextField.layer.borderWidth = 2.0;

    UIColor *placeholderColor = RGBColor(115, 55, 65, 0.55);
    NSAttributedString *attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Nhập số điện thoại"
                                                                                attributes:@{NSForegroundColorAttributeName: placeholderColor}];
    self.phoneTextField.attributedPlaceholder = attributedPlaceholder;

    UIView *leftSpacer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 44, 48)];
    self.phoneTextField.leftView = leftSpacer;
    self.phoneTextField.leftViewMode = UITextFieldViewModeAlways;

    UIView *rightWrap = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 44, 48)];
    self.eyeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.eyeButton.frame = CGRectMake(2, 4, 40, 40);
    self.eyeButton.tintColor = RGBColor(165, 28, 46, 1.0);
    [self.eyeButton setImage:[UIImage systemImageNamed:@"eye"] forState:UIControlStateNormal];
    [self.eyeButton addTarget:self action:@selector(eyeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [rightWrap addSubview:self.eyeButton];
    self.phoneTextField.rightView = rightWrap;
    self.phoneTextField.rightViewMode = UITextFieldViewModeAlways;

    [self.phoneTextField addTarget:self action:@selector(phoneNumberChanged:) forControlEvents:UIControlEventEditingChanged];
    [self.contentView addSubview:self.phoneTextField];

    // 7. Nut Run xanh thong + nut gat vang
    self.runButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.runButton setTitle:@"Run" forState:UIControlStateNormal];
    [self.runButton setTitle:@"Đã khóa" forState:UIControlStateDisabled];
    [self.runButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [self.runButton setTitleColor:RGBColor(255, 220, 220, 0.9) forState:UIControlStateDisabled];
    self.runButton.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightBold];
    self.runButton.backgroundColor = RGBColor(30, 148, 78, 1.0);
    self.runButton.layer.cornerRadius = 13;
    self.runButton.layer.borderColor = RGBColor(255, 215, 110, 0.78).CGColor;
    self.runButton.layer.borderWidth = 1.2;
    self.runButton.layer.shadowColor = RGBColor(40, 195, 100, 1.0).CGColor;
    self.runButton.layer.shadowOpacity = 0.45;
    self.runButton.layer.shadowOffset = CGSizeMake(0, 3);
    self.runButton.layer.shadowRadius = 9.0;
    [self.runButton addTarget:self action:@selector(runButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.runButton addTarget:self action:@selector(buttonTouchDown:) forControlEvents:UIControlEventTouchDown];
    [self.runButton addTarget:self action:@selector(buttonTouchUp:) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel];
    [self.contentView addSubview:self.runButton];

    self.loopSwitch = [[UISwitch alloc] init];
    self.loopSwitch.onTintColor = RGBColor(240, 185, 50, 1.0);
    self.loopSwitch.backgroundColor = RGBColor(255, 255, 255, 0.16);
    self.loopSwitch.layer.cornerRadius = 16.0;
    [self.loopSwitch addTarget:self action:@selector(loopSwitchChanged:) forControlEvents:UIControlEventValueChanged];
    [self.contentView addSubview:self.loopSwitch];

    // 8. Khung thong tin chinh (cat gon vua khit + cay thong & hop qua)
    self.infoCardView = [[UIView alloc] init];
    self.infoCardView.backgroundColor = RGBColor(64, 10, 20, 0.80);
    self.infoCardView.layer.borderColor = RGBColor(242, 192, 78, 0.82).CGColor;
    self.infoCardView.layer.borderWidth = 1.8;
    self.infoCardView.layer.cornerRadius = 16;
    self.infoCardView.layer.shadowColor = RGBColor(0, 0, 0, 1.0).CGColor;
    self.infoCardView.layer.shadowOpacity = 0.35;
    self.infoCardView.layer.shadowOffset = CGSizeMake(0, 6);
    self.infoCardView.layer.shadowRadius = 12;
    self.infoCardView.clipsToBounds = NO;
    [self.contentView addSubview:self.infoCardView];

    self.headerInfoLabel = [[UILabel alloc] init];
    self.headerInfoLabel.numberOfLines = 0;
    self.headerInfoLabel.lineBreakMode = NSLineBreakByWordWrapping;
    NSMutableParagraphStyle *para = [[NSMutableParagraphStyle alloc] init];
    para.lineSpacing = 3.0;

    NSMutableAttributedString *headerAttr = [[NSMutableAttributedString alloc] init];
    [headerAttr appendAttributedString:[[NSAttributedString alloc] initWithString:@"App remake bởi mqandzvcl\n"
                                                                        attributes:@{
                                                                            NSFontAttributeName: [UIFont systemFontOfSize:13.5 weight:UIFontWeightBold],
                                                                            NSForegroundColorAttributeName: RGBColor(255, 232, 160, 1.0),
                                                                            NSParagraphStyleAttributeName: para
                                                                        }]];
    [headerAttr appendAttributedString:[[NSAttributedString alloc] initWithString:@"Chức năng: spam SMS đến số bạn muốn\n"
                                                                        attributes:@{
                                                                            NSFontAttributeName: [UIFont systemFontOfSize:12.5 weight:UIFontWeightMedium],
                                                                            NSForegroundColorAttributeName: RGBColor(255, 242, 238, 0.96),
                                                                            NSParagraphStyleAttributeName: para
                                                                        }]];
    [headerAttr appendAttributedString:[[NSAttributedString alloc] initWithString:@"Lưu ý: App được admin share free nên nếu bạn phải mua nó có nghĩa bạn đã bị lừa."
                                                                        attributes:@{
                                                                            NSFontAttributeName: [UIFont systemFontOfSize:12.2 weight:UIFontWeightRegular],
                                                                            NSForegroundColorAttributeName: RGBColor(242, 212, 212, 0.92),
                                                                            NSParagraphStyleAttributeName: para
                                                                        }]];
    self.headerInfoLabel.attributedText = headerAttr;
    [self.infoCardView addSubview:self.headerInfoLabel];

    self.divider1 = [[UIView alloc] init];
    self.divider1.backgroundColor = RGBColor(242, 192, 78, 0.35);
    [self.infoCardView addSubview:self.divider1];

    // Mo ta (giu nguyen noi dung ban goc)
    self.descLabel = [[UILabel alloc] init];
    self.descLabel.numberOfLines = 0;
    self.descLabel.lineBreakMode = NSLineBreakByWordWrapping;
    NSMutableAttributedString *descAttr = [[NSMutableAttributedString alloc] init];
    [descAttr appendAttributedString:[[NSAttributedString alloc] initWithString:@"Mô tả.\n"
                                                                      attributes:@{
                                                                          NSFontAttributeName: [UIFont systemFontOfSize:13.0 weight:UIFontWeightBold],
                                                                          NSForegroundColorAttributeName: RGBColor(255, 232, 160, 1.0),
                                                                          NSParagraphStyleAttributeName: para
                                                                      }]];
    [descAttr appendAttributedString:[[NSAttributedString alloc] initWithString:@"• Nhập sđt vào ô nhập sđt\n• Định dạng sđt 0xx.xxxxxxx\n• Nút Run sẽ spam 1 lần\n• Nút Gạt sẽ spam vô hạn đến khi tắt"
                                                                      attributes:@{
                                                                          NSFontAttributeName: [UIFont systemFontOfSize:12.5 weight:UIFontWeightRegular],
                                                                          NSForegroundColorAttributeName: RGBColor(255, 242, 238, 0.95),
                                                                          NSParagraphStyleAttributeName: para
                                                                      }]];
    self.descLabel.attributedText = descAttr;
    [self.infoCardView addSubview:self.descLabel];
    self.successLabel = self.descLabel;

    self.divider2 = [[UIView alloc] init];
    self.divider2.backgroundColor = RGBColor(242, 192, 78, 0.35);
    [self.infoCardView addSubview:self.divider2];

    // Donate (bo dong Them Api 36.)
    self.donateLabel = [[UILabel alloc] init];
    self.donateLabel.numberOfLines = 0;
    NSMutableParagraphStyle *donatePara = [[NSMutableParagraphStyle alloc] init];
    donatePara.lineSpacing = 4.0;
    NSMutableAttributedString *donateAttr = [[NSMutableAttributedString alloc] init];
    [donateAttr appendAttributedString:[[NSAttributedString alloc] initWithString:@"Donate.\n"
                                                                        attributes:@{
                                                                            NSFontAttributeName: [UIFont systemFontOfSize:13.0 weight:UIFontWeightBold],
                                                                            NSForegroundColorAttributeName: RGBColor(255, 232, 160, 1.0),
                                                                            NSParagraphStyleAttributeName: donatePara
                                                                        }]];
    [donateAttr appendAttributedString:[[NSAttributedString alloc] initWithString:@"STK: 465446 || MBBank\n"
                                                                        attributes:@{
                                                                            NSFontAttributeName: [UIFont systemFontOfSize:13.2 weight:UIFontWeightSemibold],
                                                                            NSForegroundColorAttributeName: RGBColor(255, 218, 92, 1.0),
                                                                            NSParagraphStyleAttributeName: donatePara
                                                                        }]];
    [donateAttr appendAttributedString:[[NSAttributedString alloc] initWithString:@"Version 2.9"
                                                                        attributes:@{
                                                                            NSFontAttributeName: [UIFont systemFontOfSize:12.5 weight:UIFontWeightRegular],
                                                                            NSForegroundColorAttributeName: RGBColor(242, 210, 210, 0.90),
                                                                            NSParagraphStyleAttributeName: donatePara
                                                                        }]];
    self.donateLabel.attributedText = donateAttr;
    [self.infoCardView addSubview:self.donateLabel];

    // Cum cay thong & 3 hop qua Noel nam gon trong goc phai ben canh Donate
    self.festiveCornerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 126, 86)];
    self.festiveCornerView.userInteractionEnabled = NO;
    [self buildFestiveTreeAndGifts];
    [self.infoCardView addSubview:self.festiveCornerView];

    // 9. Khung Log trang thai
    self.logContainerView = [[UIView alloc] init];
    self.logContainerView.backgroundColor = RGBColor(30, 5, 10, 0.86);
    self.logContainerView.layer.borderColor = RGBColor(215, 165, 65, 0.55).CGColor;
    self.logContainerView.layer.borderWidth = 1.2;
    self.logContainerView.layer.cornerRadius = 14;
    self.logContainerView.clipsToBounds = YES;
    [self.contentView addSubview:self.logContainerView];

    self.logHeaderLabel = [[UILabel alloc] init];
    self.logHeaderLabel.text = @"LOG TRẠNG THÁI";
    self.logHeaderLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightBold];
    self.logHeaderLabel.textColor = RGBColor(255, 210, 110, 0.90);
    [self.logContainerView addSubview:self.logHeaderLabel];

    self.clearLogButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.clearLogButton setTitle:@"Xóa log" forState:UIControlStateNormal];
    [self.clearLogButton setTitleColor:RGBColor(255, 210, 130, 0.85) forState:UIControlStateNormal];
    self.clearLogButton.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
    [self.clearLogButton addTarget:self action:@selector(clearLogTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.logContainerView addSubview:self.clearLogButton];

    self.logTextView = [[UITextView alloc] init];
    self.logTextView.backgroundColor = [UIColor clearColor];
    self.logTextView.textColor = RGBColor(160, 245, 175, 0.95);
    self.logTextView.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
    self.logTextView.editable = NO;
    self.logTextView.showsVerticalScrollIndicator = YES;
    self.logTextView.textContainerInset = UIEdgeInsetsMake(2, 8, 8, 8);
    [self.logContainerView addSubview:self.logTextView];

    // 10. Chan trang TikTok: @mqandzaivcl (bam mo thang link TikTok)
    self.footerPillView = [[UIView alloc] init];
    self.footerPillView.backgroundColor = RGBColor(92, 16, 30, 0.82);
    self.footerPillView.layer.borderColor = RGBColor(245, 195, 80, 0.78).CGColor;
    self.footerPillView.layer.borderWidth = 1.2;
    self.footerPillView.layer.cornerRadius = 18;
    self.footerPillView.userInteractionEnabled = YES;
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(footerLabelTapped:)];
    [self.footerPillView addGestureRecognizer:tapGesture];
    [self.contentView addSubview:self.footerPillView];

    self.footerLabel = [[UILabel alloc] init];
    self.footerLabel.text = NSSENCRYPT("TikTok: @mqandzaivcl");
    self.footerLabel.textAlignment = NSTextAlignmentCenter;
    self.footerLabel.font = [UIFont systemFontOfSize:14.5 weight:UIFontWeightBold];
    self.footerLabel.textColor = RGBColor(255, 235, 165, 1.0);
    self.footerLabel.userInteractionEnabled = NO;
    [self.footerPillView addSubview:self.footerLabel];

    [self startTitleGlowAnimation];

    UITapGestureRecognizer *tapGestureRecognizer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissKeyboard:)];
    tapGestureRecognizer.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapGestureRecognizer];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];

    CGSize size = self.view.bounds.size;
    UIEdgeInsets safe = self.view.safeAreaInsets;

    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    self.bgGradientLayer.frame = self.view.bounds;
    [CATransaction commit];

    self.bokehView.frame = self.view.bounds;
    self.snowView.frame = self.view.bounds;
    if (self.snowEmitter) {
        self.snowEmitter.frame = self.snowView.bounds;
        self.snowEmitter.emitterPosition = CGPointMake(size.width / 2.0, -20.0);
        self.snowEmitter.emitterSize = CGSizeMake(size.width * 1.25, 1.0);
    }

    CGFloat lightsTop = MAX(safe.top - 4.0, 16.0);
    if (fabs(self.lastLayoutWidth - size.width) > 1.0) {
        self.lastLayoutWidth = size.width;
        [self rebuildBokehWithSize:size];
        [self rebuildChristmasLightsWithWidth:size.width topOffset:lightsTop];
    } else {
        self.lightsView.frame = CGRectMake(0, lightsTop, size.width, 40.0);
    }

    CGFloat sidePad = 20.0;
    CGFloat contentW = size.width - sidePad * 2.0;

    self.scrollView.frame = self.view.bounds;

    CGFloat y = MAX(safe.top, 20.0) + 32.0;

    self.brandLabel.frame = CGRectMake(sidePad, y, contentW, 34.0);
    y += 34.0;

    self.subtitleLabel.frame = CGRectMake(sidePad, y, contentW, 16.0);
    y += 24.0;

    self.phoneTextField.frame = CGRectMake(sidePad, y, contentW, 48.0);
    y += 48.0 + 12.0;

    CGFloat switchW = self.loopSwitch.bounds.size.width > 0 ? self.loopSwitch.bounds.size.width : 51.0;
    CGFloat runW = contentW - switchW - 14.0;
    self.runButton.frame = CGRectMake(sidePad, y, runW, 44.0);
    self.loopSwitch.center = CGPointMake(sidePad + contentW - switchW / 2.0, self.runButton.center.y);
    y += 44.0 + 14.0;

    CGFloat cardPadX = 14.0;
    CGFloat cardInnerW = contentW - cardPadX * 2.0;
    CGFloat cy = 12.0;

    CGSize hdrSize = [self.headerInfoLabel sizeThatFits:CGSizeMake(cardInnerW, CGFLOAT_MAX)];
    self.headerInfoLabel.frame = CGRectMake(cardPadX, cy, cardInnerW, ceil(hdrSize.height));
    cy += ceil(hdrSize.height) + 10.0;

    self.divider1.frame = CGRectMake(cardPadX, cy, cardInnerW, 1.0);
    cy += 1.0 + 9.0;

    CGSize descSize = [self.descLabel sizeThatFits:CGSizeMake(cardInnerW, CGFLOAT_MAX)];
    self.descLabel.frame = CGRectMake(cardPadX, cy, cardInnerW, ceil(descSize.height));
    cy += ceil(descSize.height) + 9.0;

    self.divider2.frame = CGRectMake(cardPadX, cy, cardInnerW, 1.0);
    cy += 1.0 + 6.0;

    CGFloat treeAreaW = 126.0;
    CGFloat treeAreaH = 86.0;
    CGFloat donateMaxW = MAX(140.0, cardInnerW - treeAreaW - 4.0);
    CGSize donateSize = [self.donateLabel sizeThatFits:CGSizeMake(donateMaxW, CGFLOAT_MAX)];
    CGFloat bottomRowH = MAX(ceil(donateSize.height) + 4.0, treeAreaH);

    self.donateLabel.frame = CGRectMake(cardPadX,
                                        cy + (bottomRowH - ceil(donateSize.height)) / 2.0,
                                        donateMaxW,
                                        ceil(donateSize.height));
    self.festiveCornerView.frame = CGRectMake(contentW - cardPadX - treeAreaW + 6.0,
                                              cy + bottomRowH - treeAreaH + 2.0,
                                              treeAreaW,
                                              treeAreaH);
    cy += bottomRowH + 8.0;

    self.infoCardView.frame = CGRectMake(sidePad, y, contentW, cy);
    y += cy + 12.0;

    CGFloat footerH = 36.0;
    CGFloat footerBottomPad = MAX(safe.bottom, 12.0) + 8.0;
    CGFloat minLogH = 120.0;
    CGFloat availableLogH = size.height - y - footerH - footerBottomPad - 12.0;
    CGFloat logH = MAX(minLogH, availableLogH);

    self.logContainerView.frame = CGRectMake(sidePad, y, contentW, logH);
    self.logHeaderLabel.frame = CGRectMake(12.0, 8.0, contentW - 88.0, 16.0);
    self.clearLogButton.frame = CGRectMake(contentW - 72.0, 4.0, 62.0, 24.0);
    self.logTextView.frame = CGRectMake(0, 26.0, contentW, logH - 28.0);
    y += logH + 12.0;

    CGSize footTextSize = [self.footerLabel sizeThatFits:CGSizeMake(contentW, footerH)];
    CGFloat pillW = MIN(contentW, ceil(footTextSize.width) + 38.0);
    CGFloat footerY = MAX(y, size.height - footerBottomPad - footerH);
    self.footerPillView.frame = CGRectMake((size.width - pillW) / 2.0, footerY, pillW, footerH);
    self.footerLabel.frame = self.footerPillView.bounds;

    CGFloat totalH = footerY + footerH + footerBottomPad;
    self.contentView.frame = CGRectMake(0, 0, size.width, totalH);
    self.scrollView.contentSize = CGSizeMake(size.width, totalH);
}

#pragma mark - Christmas Theme & Animations

- (void)rebuildBokehWithSize:(CGSize)size {
    for (UIView *sub in self.bokehView.subviews) {
        [sub removeFromSuperview];
    }
    NSArray<UIColor *> *colors = @[
        RGBColor(255, 195, 75, 0.14),
        RGBColor(255, 95, 95, 0.12),
        RGBColor(255, 240, 190, 0.09)
    ];
    CGPoint centers[] = {
        CGPointMake(size.width * 0.15, size.height * 0.18),
        CGPointMake(size.width * 0.85, size.height * 0.24),
        CGPointMake(size.width * 0.22, size.height * 0.56),
        CGPointMake(size.width * 0.82, size.height * 0.65),
        CGPointMake(size.width * 0.50, size.height * 0.88),
        CGPointMake(size.width * 0.72, size.height * 0.10)
    };
    CGFloat radii[] = {58, 70, 62, 74, 80, 48};

    for (NSInteger i = 0; i < 6; i++) {
        CGFloat d = radii[i] * 2.0;
        UIView *orb = [[UIView alloc] initWithFrame:CGRectMake(centers[i].x - radii[i], centers[i].y - radii[i], d, d)];
        orb.backgroundColor = colors[i % colors.count];
        orb.layer.cornerRadius = radii[i];
        orb.layer.shadowColor = colors[i % colors.count].CGColor;
        orb.layer.shadowOpacity = 1.0;
        orb.layer.shadowRadius = 24.0;
        orb.layer.shadowOffset = CGSizeZero;
        [self.bokehView addSubview:orb];

        CABasicAnimation *pulse = [CABasicAnimation animationWithKeyPath:@"opacity"];
        pulse.fromValue = @(0.45);
        pulse.toValue = @(1.0);
        pulse.duration = 2.8 + (i * 0.45);
        pulse.autoreverses = YES;
        pulse.repeatCount = HUGE_VALF;
        pulse.timeOffset = i * 0.6;
        pulse.removedOnCompletion = NO;
        [orb.layer addAnimation:pulse forKey:@"bokehPulse"];
    }
}

- (void)rebuildChristmasLightsWithWidth:(CGFloat)width topOffset:(CGFloat)topOffset {
    self.lightsView.frame = CGRectMake(0, topOffset, width, 40.0);

    for (CALayer *b in self.bulbLayers) {
        [b removeFromSuperlayer];
    }
    [self.bulbLayers removeAllObjects];

    UIBezierPath *wirePath = [UIBezierPath bezierPath];
    for (CGFloat x = 0; x <= width; x += 4.0) {
        CGFloat y = 11.0 + 7.5 * sin((x / MAX(1.0, width)) * M_PI * 2.0);
        if (x == 0) {
            [wirePath moveToPoint:CGPointMake(x, y)];
        } else {
            [wirePath addLineToPoint:CGPointMake(x, y)];
        }
    }
    self.wireLayer.path = wirePath.CGPath;

    NSArray<UIColor *> *bulbColors = @[
        RGBColor(255, 78, 78, 1.0),
        RGBColor(255, 215, 70, 1.0),
        RGBColor(70, 232, 130, 1.0),
        RGBColor(115, 205, 255, 1.0),
        RGBColor(255, 245, 210, 1.0)
    ];

    NSInteger count = MAX(8, (NSInteger)(width / 38.0));
    CGFloat spacing = width / (CGFloat)(count + 1);

    for (NSInteger i = 0; i < count; i++) {
        CGFloat bx = spacing * (i + 1);
        CGFloat wireY = 11.0 + 7.5 * sin((bx / MAX(1.0, width)) * M_PI * 2.0);

        CALayer *cap = [CALayer layer];
        cap.frame = CGRectMake(bx - 2.0, wireY - 1.0, 4.0, 4.5);
        cap.backgroundColor = RGBColor(65, 70, 62, 1.0).CGColor;
        cap.cornerRadius = 1.0;
        [self.lightsView.layer addSublayer:cap];
        [self.bulbLayers addObject:cap];

        UIColor *c = bulbColors[i % bulbColors.count];
        CALayer *bulb = [CALayer layer];
        bulb.frame = CGRectMake(bx - 4.2, wireY + 3.0, 8.4, 11.0);
        bulb.backgroundColor = c.CGColor;
        bulb.cornerRadius = 4.2;
        bulb.shadowColor = c.CGColor;
        bulb.shadowOffset = CGSizeZero;
        bulb.shadowRadius = 7.5;
        bulb.shadowOpacity = 1.0;
        [self.lightsView.layer addSublayer:bulb];
        [self.bulbLayers addObject:bulb];

        CABasicAnimation *blink = [CABasicAnimation animationWithKeyPath:@"opacity"];
        blink.fromValue = @(0.28);
        blink.toValue = @(1.0);
        blink.duration = 0.70 + (i % 4) * 0.22;
        blink.autoreverses = YES;
        blink.repeatCount = HUGE_VALF;
        blink.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
        blink.timeOffset = i * 0.35;
        blink.removedOnCompletion = NO;
        [bulb addAnimation:blink forKey:@"twinkle"];

        CABasicAnimation *glow = [CABasicAnimation animationWithKeyPath:@"shadowRadius"];
        glow.fromValue = @(2.0);
        glow.toValue = @(10.5);
        glow.duration = blink.duration;
        glow.autoreverses = YES;
        glow.repeatCount = HUGE_VALF;
        glow.timeOffset = blink.timeOffset;
        glow.removedOnCompletion = NO;
        [bulb addAnimation:glow forKey:@"glowPulse"];
    }
}

- (UIImage *)snowflakeImageWithSize:(CGFloat)size {
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(size, size)];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext * _Nonnull ctx) {
        CGContextRef c = ctx.CGContext;
        CGFloat mid = size / 2.0;
        CGFloat r = size * 0.42;
        CGContextSetStrokeColorWithColor(c, [UIColor whiteColor].CGColor);
        CGContextSetLineCap(c, kCGLineCapRound);
        CGContextSetLineWidth(c, MAX(1.0, size * 0.08));

        for (int i = 0; i < 6; i++) {
            CGFloat ang = i * M_PI / 3.0;
            CGFloat x2 = mid + cos(ang) * r;
            CGFloat y2 = mid + sin(ang) * r;
            CGContextMoveToPoint(c, mid, mid);
            CGContextAddLineToPoint(c, x2, y2);

            CGFloat bx = mid + cos(ang) * (r * 0.62);
            CGFloat by = mid + sin(ang) * (r * 0.62);
            CGFloat angL = ang - 0.65;
            CGFloat angR = ang + 0.65;
            CGFloat br = r * 0.33;
            CGContextMoveToPoint(c, bx, by);
            CGContextAddLineToPoint(c, bx + cos(angL) * br, by + sin(angL) * br);
            CGContextMoveToPoint(c, bx, by);
            CGContextAddLineToPoint(c, bx + cos(angR) * br, by + sin(angR) * br);
        }
        CGContextStrokePath(c);
    }];
}

- (UIImage *)snowDotImageWithSize:(CGFloat)size {
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(size, size)];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext * _Nonnull ctx) {
        CGContextRef c = ctx.CGContext;
        CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
        CGFloat comps[] = {
            1.0, 1.0, 1.0, 1.0,
            1.0, 1.0, 1.0, 0.0
        };
        CGFloat locs[] = {0.0, 1.0};
        CGGradientRef grad = CGGradientCreateWithColorComponents(cs, comps, locs, 2);
        CGPoint center = CGPointMake(size / 2.0, size / 2.0);
        CGContextDrawRadialGradient(c, grad, center, 0, center, size / 2.0, 0);
        CGGradientRelease(grad);
        CGColorSpaceRelease(cs);
    }];
}

- (void)setupSnowfall {
    CGFloat screenScale = [UIScreen mainScreen].scale;
    self.snowEmitter = [CAEmitterLayer layer];
    self.snowEmitter.emitterPosition = CGPointMake(self.view.bounds.size.width / 2.0, -20.0);
    self.snowEmitter.emitterSize = CGSizeMake(self.view.bounds.size.width * 1.15, 1.0);
    self.snowEmitter.emitterShape = kCAEmitterLayerLine;

    // Hat tuyet nho li ti, thua va nhe mat
    CAEmitterCell *smallDot = [CAEmitterCell emitterCell];
    smallDot.contents = (__bridge id)[self snowDotImageWithSize:8].CGImage;
    smallDot.contentsScale = screenScale;
    smallDot.birthRate = 5.0;
    smallDot.lifetime = 15.0;
    smallDot.velocity = 28.0;
    smallDot.velocityRange = 14.0;
    smallDot.yAcceleration = 5.0;
    smallDot.xAcceleration = 3.0;
    smallDot.emissionLongitude = M_PI;
    smallDot.emissionRange = 0.22;
    smallDot.scale = 0.45;
    smallDot.scaleRange = 0.20;
    smallDot.alphaSpeed = -0.04;
    smallDot.alphaRange = 0.30;

    // Hat tuyet vua mem mai
    CAEmitterCell *medDot = [CAEmitterCell emitterCell];
    medDot.contents = (__bridge id)[self snowDotImageWithSize:10].CGImage;
    medDot.contentsScale = screenScale;
    medDot.birthRate = 2.2;
    medDot.lifetime = 13.0;
    medDot.velocity = 42.0;
    medDot.velocityRange = 16.0;
    medDot.yAcceleration = 7.0;
    medDot.xAcceleration = -4.0;
    medDot.emissionLongitude = M_PI;
    medDot.emissionRange = 0.25;
    medDot.scale = 0.55;
    medDot.scaleRange = 0.18;
    medDot.alphaSpeed = -0.04;

    // Bong tuyet 6 canh nho, sac net, roi thua
    CAEmitterCell *flake = [CAEmitterCell emitterCell];
    flake.contents = (__bridge id)[self snowflakeImageWithSize:16].CGImage;
    flake.contentsScale = screenScale;
    flake.birthRate = 0.9;
    flake.lifetime = 14.0;
    flake.velocity = 36.0;
    flake.velocityRange = 14.0;
    flake.yAcceleration = 6.0;
    flake.xAcceleration = 4.0;
    flake.emissionLongitude = M_PI;
    flake.emissionRange = 0.30;
    flake.spin = 0.45;
    flake.spinRange = 0.70;
    flake.scale = 0.65;
    flake.scaleRange = 0.22;
    flake.alphaRange = 0.25;
    flake.alphaSpeed = -0.04;

    self.snowEmitter.emitterCells = @[smallDot, medDot, flake];
    self.snowEmitter.opacity = 0.68;
    [self.snowView.layer addSublayer:self.snowEmitter];
}

- (void)buildFestiveTreeAndGifts {
    CALayer *root = self.festiveCornerView.layer;

    // Tuyet nhe duoi chan cay & hop qua
    CAShapeLayer *mound = [CAShapeLayer layer];
    UIBezierPath *moundPath = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(6, 72, 114, 14)];
    mound.path = moundPath.CGPath;
    mound.fillColor = RGBColor(255, 248, 240, 0.22).CGColor;
    [root addSublayer:mound];

    // Than cay
    CAShapeLayer *trunk = [CAShapeLayer layer];
    trunk.path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(60, 68, 12, 11) cornerRadius:2].CGPath;
    trunk.fillColor = RGBColor(125, 74, 34, 1.0).CGColor;
    [root addSublayer:trunk];

    // 3 tang cay thong
    CGFloat cx = 66.0;
    NSArray<NSValue *> *tiers = @[
        [NSValue valueWithCGRect:CGRectMake(cx - 28, 42, 56, 28)],
        [NSValue valueWithCGRect:CGRectMake(cx - 22, 27, 44, 24)],
        [NSValue valueWithCGRect:CGRectMake(cx - 15, 13, 30, 21)]
    ];
    NSArray<UIColor *> *tierColors = @[
        RGBColor(24, 122, 62, 1.0),
        RGBColor(32, 148, 76, 1.0),
        RGBColor(45, 172, 92, 1.0)
    ];

    for (NSInteger i = 0; i < 3; i++) {
        CGRect r = tiers[i].CGRectValue;
        UIBezierPath *tri = [UIBezierPath bezierPath];
        [tri moveToPoint:CGPointMake(CGRectGetMidX(r), CGRectGetMinY(r))];
        [tri addLineToPoint:CGPointMake(CGRectGetMinX(r), CGRectGetMaxY(r))];
        [tri addLineToPoint:CGPointMake(CGRectGetMaxX(r), CGRectGetMaxY(r))];
        [tri closePath];

        CAShapeLayer *layer = [CAShapeLayer layer];
        layer.path = tri.CGPath;
        layer.fillColor = tierColors[i].CGColor;
        layer.lineJoin = kCALineJoinRound;
        [root addSublayer:layer];
    }

    // Day kim tuyen vang
    UIBezierPath *garland = [UIBezierPath bezierPath];
    [garland moveToPoint:CGPointMake(cx - 10, 29)];
    [garland addQuadCurveToPoint:CGPointMake(cx + 12, 31) controlPoint:CGPointMake(cx + 1, 35)];
    [garland moveToPoint:CGPointMake(cx - 18, 45)];
    [garland addQuadCurveToPoint:CGPointMake(cx + 18, 47) controlPoint:CGPointMake(cx, 53)];
    [garland moveToPoint:CGPointMake(cx - 24, 62)];
    [garland addQuadCurveToPoint:CGPointMake(cx + 24, 63) controlPoint:CGPointMake(cx + 2, 69)];
    CAShapeLayer *garlandLayer = [CAShapeLayer layer];
    garlandLayer.path = garland.CGPath;
    garlandLayer.fillColor = [UIColor clearColor].CGColor;
    garlandLayer.strokeColor = RGBColor(255, 215, 85, 0.85).CGColor;
    garlandLayer.lineWidth = 1.4;
    garlandLayer.lineCap = kCALineCapRound;
    [root addSublayer:garlandLayer];

    // Ngoi sao phat sang tren dinh cay
    UIBezierPath *starPath = [UIBezierPath bezierPath];
    CGPoint sc = CGPointMake(cx, 11.5);
    CGFloat outerR = 7.5;
    CGFloat innerR = 3.2;
    for (int i = 0; i < 10; i++) {
        CGFloat rad = (i % 2 == 0) ? outerR : innerR;
        CGFloat ang = -M_PI_2 + i * (M_PI / 5.0);
        CGPoint p = CGPointMake(sc.x + cos(ang) * rad, sc.y + sin(ang) * rad);
        if (i == 0) [starPath moveToPoint:p];
        else [starPath addLineToPoint:p];
    }
    [starPath closePath];
    CAShapeLayer *star = [CAShapeLayer layer];
    star.path = starPath.CGPath;
    star.fillColor = RGBColor(255, 224, 80, 1.0).CGColor;
    star.shadowColor = RGBColor(255, 200, 50, 1.0).CGColor;
    star.shadowOffset = CGSizeZero;
    star.shadowRadius = 6.0;
    star.shadowOpacity = 1.0;
    [root addSublayer:star];

    CABasicAnimation *starGlow = [CABasicAnimation animationWithKeyPath:@"opacity"];
    starGlow.fromValue = @(0.62);
    starGlow.toValue = @(1.0);
    starGlow.duration = 0.85;
    starGlow.autoreverses = YES;
    starGlow.repeatCount = HUGE_VALF;
    starGlow.removedOnCompletion = NO;
    [star addAnimation:starGlow forKey:@"starGlow"];

    // Den nhay / qua chau tren cay thong
    CGPoint ornaments[] = {
        CGPointMake(cx - 5, 25), CGPointMake(cx + 6, 30),
        CGPointMake(cx - 12, 41), CGPointMake(cx + 1, 44), CGPointMake(cx + 14, 42),
        CGPointMake(cx - 18, 57), CGPointMake(cx - 4, 60), CGPointMake(cx + 10, 58), CGPointMake(cx + 21, 61)
    };
    NSArray<UIColor *> *ornColors = @[
        RGBColor(255, 75, 85, 1.0),
        RGBColor(255, 220, 75, 1.0),
        RGBColor(110, 215, 255, 1.0),
        RGBColor(255, 245, 220, 1.0)
    ];
    for (int i = 0; i < 9; i++) {
        UIColor *oc = ornColors[i % ornColors.count];
        CALayer *dot = [CALayer layer];
        dot.frame = CGRectMake(ornaments[i].x - 2.3, ornaments[i].y - 2.3, 4.6, 4.6);
        dot.cornerRadius = 2.3;
        dot.backgroundColor = oc.CGColor;
        dot.shadowColor = oc.CGColor;
        dot.shadowOffset = CGSizeZero;
        dot.shadowRadius = 3.5;
        dot.shadowOpacity = 1.0;
        [root addSublayer:dot];

        CABasicAnimation *tw = [CABasicAnimation animationWithKeyPath:@"opacity"];
        tw.fromValue = @(0.32);
        tw.toValue = @(1.0);
        tw.duration = 0.65 + (i % 4) * 0.22;
        tw.autoreverses = YES;
        tw.repeatCount = HUGE_VALF;
        tw.timeOffset = i * 0.28;
        tw.removedOnCompletion = NO;
        [dot addAnimation:tw forKey:@"ornTwinkle"];
    }

    // 3 hop qua Noel
    [self addGiftBoxToLayer:root rect:CGRectMake(14, 58, 22, 21) boxColor:RGBColor(218, 42, 56, 1.0) ribbonColor:RGBColor(255, 215, 78, 1.0)];
    [self addGiftBoxToLayer:root rect:CGRectMake(92, 56, 24, 23) boxColor:RGBColor(34, 158, 86, 1.0) ribbonColor:RGBColor(235, 62, 72, 1.0)];
    [self addGiftBoxToLayer:root rect:CGRectMake(34, 64, 18, 16) boxColor:RGBColor(242, 190, 52, 1.0) ribbonColor:RGBColor(210, 38, 52, 1.0)];
}

- (void)addGiftBoxToLayer:(CALayer *)parent rect:(CGRect)rect boxColor:(UIColor *)boxColor ribbonColor:(UIColor *)ribbonColor {
    CAShapeLayer *box = [CAShapeLayer layer];
    box.path = [UIBezierPath bezierPathWithRoundedRect:rect cornerRadius:2.5].CGPath;
    box.fillColor = boxColor.CGColor;
    [parent addSublayer:box];

    CGRect lidRect = CGRectMake(rect.origin.x - 1.5, rect.origin.y - 1.0, rect.size.width + 3.0, 5.5);
    CAShapeLayer *lid = [CAShapeLayer layer];
    lid.path = [UIBezierPath bezierPathWithRoundedRect:lidRect cornerRadius:1.8].CGPath;
    lid.fillColor = boxColor.CGColor;
    lid.strokeColor = [UIColor colorWithWhite:1.0 alpha:0.22].CGColor;
    lid.lineWidth = 0.6;
    [parent addSublayer:lid];

    CALayer *vRib = [CALayer layer];
    vRib.frame = CGRectMake(CGRectGetMidX(rect) - 1.6, rect.origin.y - 1.0, 3.2, rect.size.height + 1.0);
    vRib.backgroundColor = ribbonColor.CGColor;
    [parent addSublayer:vRib];

    CALayer *hRib = [CALayer layer];
    hRib.frame = CGRectMake(rect.origin.x, CGRectGetMidY(rect) - 1.0, rect.size.width, 2.8);
    hRib.backgroundColor = ribbonColor.CGColor;
    [parent addSublayer:hRib];

    CGFloat bowX = CGRectGetMidX(rect);
    CGFloat bowY = rect.origin.y - 3.5;
    CAShapeLayer *bow = [CAShapeLayer layer];
    UIBezierPath *bp = [UIBezierPath bezierPath];
    [bp appendPath:[UIBezierPath bezierPathWithOvalInRect:CGRectMake(bowX - 6.0, bowY - 1.5, 6.0, 4.2)]];
    [bp appendPath:[UIBezierPath bezierPathWithOvalInRect:CGRectMake(bowX, bowY - 1.5, 6.0, 4.2)]];
    bow.path = bp.CGPath;
    bow.fillColor = [UIColor clearColor].CGColor;
    bow.strokeColor = ribbonColor.CGColor;
    bow.lineWidth = 1.6;
    [parent addSublayer:bow];
}

- (void)startTitleGlowAnimation {
    CABasicAnimation *glow = [CABasicAnimation animationWithKeyPath:@"shadowRadius"];
    glow.fromValue = @(5.0);
    glow.toValue = @(14.0);
    glow.duration = 1.8;
    glow.autoreverses = YES;
    glow.repeatCount = HUGE_VALF;
    glow.removedOnCompletion = NO;
    [self.brandLabel.layer addAnimation:glow forKey:@"titleGlow"];
}

- (void)buttonTouchDown:(UIButton *)sender {
    [UIView animateWithDuration:0.1 animations:^{
        sender.transform = CGAffineTransformMakeScale(0.95, 0.95);
    }];
}

- (void)buttonTouchUp:(UIButton *)sender {
    [UIView animateWithDuration:0.22 delay:0 usingSpringWithDamping:0.55 initialSpringVelocity:0.6 options:UIViewAnimationOptionAllowUserInteraction animations:^{
        sender.transform = CGAffineTransformIdentity;
    } completion:nil];
}

- (void)clearLogTapped:(id)sender {
    self.logTextView.text = @"";
}

#pragma mark - Original App Logic

//hàm mở url
- (void)openURL {
    NSURL *url = [NSURL URLWithString:NSSENCRYPT("https://thongoakardusti.net/4/8602224")];
    if ([[UIApplication sharedApplication] canOpenURL:url]) {
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
    } else {
        NSLog(@"Không thể mở URL: %@", url);
    }
}

// hàm hiển thị log
- (void)logMessage:(NSString *)message {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.logTextView.text = [self.logTextView.text stringByAppendingFormat:@"%@\n", message];
        if (self.logTextView.text.length > 0) {
            [self.logTextView scrollRangeToVisible:NSMakeRange(self.logTextView.text.length - 1, 1)];
        }
    });
}

#pragma mark - Admin Number Protection

- (NSSet<NSString *> *)blockedAdminPhoneHashes {
    static NSSet<NSString *> *hashes = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        hashes = [NSSet setWithObjects:
            @"fa3746f427061659038cb632fa9693bccdfd0d1471e9a77b66d0c23ce28d38c2",
            @"0acc408cb22ae663f61d3bccfc0af1363f5bad762c754a1ff10b6e1e412cc852",
            @"4f849123e8246fbb47bf2d8a7941e62de1ee15626c7031b34298cbc1cfe7fed6",
            nil];
    });
    return hashes;
}

- (NSString *)normalizePhoneNumber:(NSString *)rawPhone {
    if (!rawPhone || rawPhone.length == 0) {
        return @"";
    }
    NSMutableString *digits = [NSMutableString stringWithCapacity:rawPhone.length];
    NSUInteger len = rawPhone.length;
    for (NSUInteger i = 0; i < len; i++) {
        unichar c = [rawPhone characterAtIndex:i];
        if (c >= '0' && c <= '9') {
            [digits appendFormat:@"%c", (char)c];
        } else if (c >= 0xFF10 && c <= 0xFF19) {
            [digits appendFormat:@"%c", (char)('0' + (c - 0xFF10))];
        } else if (c >= 0x0660 && c <= 0x0669) {
            [digits appendFormat:@"%c", (char)('0' + (c - 0x0660))];
        } else if (c >= 0x06F0 && c <= 0x06F9) {
            [digits appendFormat:@"%c", (char)('0' + (c - 0x06F0))];
        } else if (c >= 0xD800 && c <= 0xDBFF && (i + 1) < len) {
            unichar low = [rawPhone characterAtIndex:i + 1];
            if (low >= 0xDC00 && low <= 0xDFFF) {
                uint32_t cp = (((uint32_t)(c - 0xD800)) << 10) + (uint32_t)(low - 0xDC00) + 0x10000;
                if (cp >= 0x1D7CE && cp <= 0x1D7FF) {
                    [digits appendFormat:@"%c", (char)('0' + ((cp - 0x1D7CE) % 10))];
                }
                i++;
            }
        }
    }

    NSString *result = [digits copy];
    if ([result hasPrefix:@"0084"] && result.length >= 13) {
        result = [@"0" stringByAppendingString:[result substringFromIndex:4]];
    } else if ([result hasPrefix:@"084"] && result.length >= 12) {
        result = [@"0" stringByAppendingString:[result substringFromIndex:3]];
    } else if ([result hasPrefix:@"84"] && result.length >= 11) {
        result = [@"0" stringByAppendingString:[result substringFromIndex:2]];
    }
    while ([result hasPrefix:@"00"] && result.length > 10) {
        result = [result substringFromIndex:1];
    }
    if (result.length == 9) {
        result = [@"0" stringByAppendingString:result];
    }
    return result;
}

- (NSString *)sha256HexForString:(NSString *)input {
    if (!input) {
        return @"";
    }
    NSData *data = [input dataUsingEncoding:NSUTF8StringEncoding];
    if (!data) {
        return @"";
    }
    unsigned char digest[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(data.bytes, (CC_LONG)data.length, digest);
    NSMutableString *hex = [NSMutableString stringWithCapacity:CC_SHA256_DIGEST_LENGTH * 2];
    for (int i = 0; i < CC_SHA256_DIGEST_LENGTH; i++) {
        [hex appendFormat:@"%02x", digest[i]];
    }
    return [hex copy];
}

- (BOOL)isBlockedAdminPhone:(NSString *)rawPhone {
    NSString *normalized = [self normalizePhoneNumber:rawPhone];
    if (normalized.length == 0) {
        return NO;
    }
    NSString *salted = [NSString stringWithFormat:@"%@:%@", kAdminBlockSalt, normalized];
    NSString *digest = [self sha256HexForString:salted];
    return [[self blockedAdminPhoneHashes] containsObject:digest];
}

- (void)stopSpamLoopIfActive {
    if (self.loopTimer) {
        [self.loopTimer invalidate];
        self.loopTimer = nil;
    }
    self.isLooping = NO;
    if (self.loopSwitch.isOn) {
        [self.loopSwitch setOn:NO animated:YES];
    }
}

- (void)applyAdminLockUI:(BOOL)locked {
    if (locked) {
        [self stopSpamLoopIfActive];
        self.runButton.enabled = NO;
        self.runButton.alpha = 0.58;
        self.runButton.backgroundColor = RGBColor(125, 28, 38, 1.0);
        self.runButton.layer.borderColor = RGBColor(255, 90, 95, 0.75).CGColor;
        self.runButton.layer.shadowOpacity = 0.0;

        self.loopSwitch.enabled = NO;
        self.loopSwitch.alpha = 0.45;

        self.phoneTextField.layer.borderColor = RGBColor(255, 50, 60, 1.0).CGColor;
        self.phoneTextField.layer.borderWidth = 2.6;
    } else {
        self.runButton.enabled = YES;
        self.runButton.alpha = 1.0;
        self.runButton.backgroundColor = RGBColor(30, 148, 78, 1.0);
        self.runButton.layer.borderColor = RGBColor(255, 215, 110, 0.78).CGColor;
        self.runButton.layer.shadowOpacity = 0.45;

        self.loopSwitch.enabled = YES;
        self.loopSwitch.alpha = 1.0;

        self.phoneTextField.layer.borderWidth = 2.0;
    }
}

- (void)showAdminBlockedPopup {
    dispatch_async(dispatch_get_main_queue(), ^{
        [MBProgressHUD hideHUDForView:self.view animated:NO];

        if (@available(iOS 10.0, *)) {
            UINotificationFeedbackGenerator *gen = [[UINotificationFeedbackGenerator alloc] init];
            [gen notificationOccurred:UINotificationFeedbackTypeError];
        }

        CAKeyframeAnimation *shake = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
        shake.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear];
        shake.duration = 0.42;
        shake.values = @[@(-10), @(10), @(-8), @(8), @(-4), @(4), @(0)];
        [self.phoneTextField.layer addAnimation:shake forKey:@"adminBlockShake"];

        if (self.presentedViewController != nil) {
            return;
        }
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Cảnh báo!"
                                                                       message:@"??? m định spam admin à, có cái Đầu Buồi nhé"
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
    });
}

- (BOOL)enforceAdminBlockForPhone:(NSString *)rawPhone showPopup:(BOOL)showPopup {
    BOOL blocked = [self isBlockedAdminPhone:rawPhone];
    if (blocked) {
        BOOL newlyLocked = !self.isAdminNumberLocked;
        self.isAdminNumberLocked = YES;
        if ([NSThread isMainThread]) {
            [self applyAdminLockUI:YES];
        } else {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self applyAdminLockUI:YES];
            });
        }
        if (newlyLocked) {
            [self logMessage:@"[BLOCKED] Đã chặn thao tác với số Admin!"];
        }
        if (showPopup || newlyLocked) {
            [self showAdminBlockedPopup];
        }
        return YES;
    } else if (self.isAdminNumberLocked) {
        self.isAdminNumberLocked = NO;
        if ([NSThread isMainThread]) {
            [self applyAdminLockUI:NO];
        } else {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self applyAdminLockUI:NO];
            });
        }
    }
    return NO;
}

- (void)phoneNumberChanged:(UITextField *)textField {
    if ([self enforceAdminBlockForPhone:textField.text showPopup:NO]) {
        return;
    }

    NSString *phoneNumber = [self normalizePhoneNumber:textField.text];
    if (phoneNumber.length == 0) {
        self.phoneTextField.layer.borderColor = RGBColor(255, 90, 95, 1.0).CGColor;
    } else if (phoneNumber.length < 10) {
        self.phoneTextField.layer.borderColor = RGBColor(245, 195, 70, 1.0).CGColor;
    } else if (phoneNumber.length == 10 && [phoneNumber hasPrefix:@"0"]) {
        self.phoneTextField.layer.borderColor = RGBColor(46, 210, 115, 1.0).CGColor;
    } else {
        self.phoneTextField.layer.borderColor = RGBColor(255, 90, 95, 1.0).CGColor;
    }
}

- (void)eyeButtonTapped:(id)sender {
    self.isPhoneVisible = !self.isPhoneVisible;
    self.phoneTextField.secureTextEntry = !self.isPhoneVisible;
    [self.eyeButton setImage:[UIImage systemImageNamed:self.isPhoneVisible ? @"eye.slash" : @"eye"] forState:UIControlStateNormal];
}

- (void)loopSwitchChanged:(id)sender {
    if (self.loopSwitch.isOn) {
        if ([self enforceAdminBlockForPhone:self.phoneTextField.text showPopup:YES]) {
            return;
        }
        self.isLooping = YES;
        [self showHUDWithMessage:@"Đã Bắt Đầu Spam" duration:1.5];
        self.loopTimer = [NSTimer scheduledTimerWithTimeInterval:2.0 target:self selector:@selector(sendOTPAndNewOTPRequests) userInfo:nil repeats:YES];
    } else {
        self.isLooping = NO;
        [self.loopTimer invalidate];
        self.loopTimer = nil;
        [self showHUDWithMessage:@"Bắt Đầu Dừng Hết Tiến Trình" duration:1.0];
    }
}

- (void)sendOTPAndNewOTPRequests {
    if ([NSThread isMainThread]) {
        if ([self enforceAdminBlockForPhone:self.phoneTextField.text showPopup:YES]) {
            return;
        }
    } else {
        if (self.isAdminNumberLocked) {
            return;
        }
        __block BOOL blocked = NO;
        dispatch_sync(dispatch_get_main_queue(), ^{
            blocked = [self enforceAdminBlockForPhone:self.phoneTextField.text showPopup:YES];
        });
        if (blocked) {
            return;
        }
    }

    [self tv360];
    [self viettel_login_dang_nhap];
    [self viettel_tao_tai_khoan];
    [self sapo_tao_acc];
    [self modcha];
    [self vieon];
    [self fptshop];
    [self fptshop1];
    [self galaxyplay];
    [self Shine30];
    [self Shine30_test];
    [self cathay];
    [self dominos];
    [self batdongsan];
    [self fahase];
    [self shopiness];
    [self viettelpost];
    [self bibabo];
    [self owen];
    [self pnj];
    [self f88];
    [self heyu];
    [self thecoffee];
    [self dienmayxanh];
    [self kingfoodmart];
    [self ghn];
    [self lottemart];
    [self vayvnd];
    [self vato];
    [self nhathuoclongchau];
    [self vinamilk];
    [self glxplay];
    [self shopee];
    [self watsons];
    [self tokyolife];
    [self go2joy];
}

- (void)runButtonTapped:(id)sender {
    if ([self enforceAdminBlockForPhone:self.phoneTextField.text showPopup:YES]) {
        return;
    }

    self.currentHUD = [MBProgressHUD showHUDAddedTo:self.view animated:YES];
    self.currentHUD.mode = MBProgressHUDModeIndeterminate;
    self.currentHUD.label.text = @"Đã Bắt Đầu Spam";

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if ([self enforceAdminBlockForPhone:self.phoneTextField.text showPopup:YES]) {
            [self.currentHUD hideAnimated:NO];
            return;
        }

        NSString *phoneSnapshot = [self.phoneTextField.text copy];
        self.currentHUD.label.text = @"Đang Gửi Yêu Cầu Spam";

        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            if (self.isAdminNumberLocked || [self isBlockedAdminPhone:phoneSnapshot]) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.currentHUD hideAnimated:NO];
                });
                return;
            }

            [self tv360];
            [self viettel_login_dang_nhap];
            [self viettel_tao_tai_khoan];
            [self sapo_tao_acc];
            [self modcha];
            [self vieon];
            [self fptshop];
            [self fptshop1];
            [self galaxyplay];
            [self Shine30];
            [self Shine30_test];
            [self cathay];
            [self dominos];
            [self batdongsan];
            [self fahase];
            [self shopiness];
            [self viettelpost];
            [self bibabo];
            [self owen];
            [self pnj];
            [self f88];
            [self heyu];
            [self thecoffee];
            [self dienmayxanh];
            [self kingfoodmart];
            [self ghn];
            [self lottemart];
            [self vayvnd];
            [self vato];
            [self nhathuoclongchau];
            [self vinamilk];
            [self glxplay];
            [self shopee];
            [self watsons];
            [self tokyolife];
            [self go2joy];

            dispatch_async(dispatch_get_main_queue(), ^{
                self.currentHUD.label.text = @"Đã Gửi Yêu Cầu Spam Xong";
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [self.currentHUD hideAnimated:YES];
                });
            });
        });
    });
}

- (void)footerLabelTapped:(id)sender {
    NSURL *url = [NSURL URLWithString:NSSENCRYPT("https://www.tiktok.com/@mqandzaivcl")];
    [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
}

#import "apiotp.h"

#pragma mark - UITextFieldDelegate

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

- (void)textFieldDidEndEditing:(UITextField *)textField {
    if (textField == self.phoneTextField) {
        [self enforceAdminBlockForPhone:textField.text showPopup:NO];
    }
}

#pragma mark - Dismiss Keyboard

- (void)dismissKeyboard:(UITapGestureRecognizer *)gesture {
    [self.view endEditing:YES];
}

#pragma mark - MBProgressHUD

- (void)showHUDWithMessage:(NSString *)message duration:(NSTimeInterval)duration {
    MBProgressHUD *hud = [MBProgressHUD showHUDAddedTo:self.view animated:YES];
    hud.mode = MBProgressHUDModeIndeterminate;
    hud.label.text = message;

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(duration * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [hud hideAnimated:YES];
    });
}

- (void)showHUDWithMessage:(NSString *)message {
    MBProgressHUD *hud = [MBProgressHUD showHUDAddedTo:self.view animated:YES];
    hud.mode = MBProgressHUDModeIndeterminate;
    hud.label.text = message;
}

- (void)hideHUD {
    [MBProgressHUD hideHUDForView:self.view animated:YES];
}

@end
