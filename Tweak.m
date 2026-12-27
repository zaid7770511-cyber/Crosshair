#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

static UIWindow *gameWindow(void) {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class]) continue;
        for (UIWindow *w in ((UIWindowScene *)scene).windows)
            if (w.isKeyWindow) return w;
    }
    return nil;
}

@interface XHController : NSObject <UIGestureRecognizerDelegate>
@end

@implementation XHController {
    CALayer *_cross;
    UIView *_panel;
    UILongPressGestureRecognizer *_press;
}

- (void)start {
    [NSUserDefaults.standardUserDefaults registerDefaults:@{
        @"xh_mode": @0, @"xh_color": @0, @"xh_dot": @6, @"xh_len": @10,
        @"xh_thick": @2, @"xh_gap": @4, @"xh_alpha": @1 }];

    _cross = [CALayer layer];
    _cross.zPosition = 10000;

    // меню: удерживать три пальца
    _press = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(toggle:)];
    _press.numberOfTouchesRequired = 3;
    _press.minimumPressDuration = 0.5;
    _press.allowableMovement = 30;
    _press.cancelsTouchesInView = NO;
    _press.delaysTouchesEnded = NO;
    _press.delegate = self;

    [self draw];
    [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(tick) userInfo:nil repeats:YES];
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)a
    shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)b {
    return YES;
}

- (void)tick {
    UIWindow *w = gameWindow();
    if (!w) return;
    if (_press.view != w) [w addGestureRecognizer:_press];

    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    if (_cross.superlayer != w.layer) [w.layer addSublayer:_cross];
    _cross.position = CGPointMake(CGRectGetMidX(w.bounds), CGRectGetMidY(w.bounds));
    [CATransaction commit];
}

- (void)addRect:(CGRect)rect radius:(CGFloat)radius color:(UIColor *)color {
    CALayer *layer = [CALayer layer];
    layer.frame = rect;
    layer.cornerRadius = radius;
    layer.backgroundColor = color.CGColor;
    [_cross addSublayer:layer];
}

- (void)draw {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    NSArray<UIColor *> *colors = @[UIColor.redColor, UIColor.greenColor, UIColor.cyanColor,
                                   UIColor.yellowColor, UIColor.whiteColor];
    UIColor *color = colors[MIN(MAX([d integerForKey:@"xh_color"], 0), 4)];
    NSInteger mode = [d integerForKey:@"xh_mode"];

    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    _cross.sublayers = nil;
    _cross.opacity = [d floatForKey:@"xh_alpha"];

    if (mode != 1) {   // точка
        CGFloat s = [d floatForKey:@"xh_dot"];
        [self addRect:CGRectMake(-s / 2, -s / 2, s, s) radius:s / 2 color:color];
    }
    if (mode != 0) {   // полоски
        CGFloat len = [d floatForKey:@"xh_len"];
        CGFloat t = [d floatForKey:@"xh_thick"];
        CGFloat gap = [d floatForKey:@"xh_gap"];
        [self addRect:CGRectMake(-gap - len, -t / 2, len, t) radius:0 color:color];
        [self addRect:CGRectMake(gap, -t / 2, len, t) radius:0 color:color];
        [self addRect:CGRectMake(-t / 2, -gap - len, t, len) radius:0 color:color];
        [self addRect:CGRectMake(-t / 2, gap, t, len) radius:0 color:color];
    }
    [CATransaction commit];
}

- (void)toggle:(UIGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateBegan) return;
    if (_panel.superview) [self close];
    else [self showPanel];
}

- (void)close {
    [_panel removeFromSuperview];
}

- (void)showPanel {
    UIWindow *w = gameWindow();
    if (!w) return;
    CGFloat h = 300;
    BOOL portrait = w.bounds.size.height > w.bounds.size.width;
    CGFloat y = portrait ? w.safeAreaInsets.top + 8 : MAX(8, (w.bounds.size.height - h) / 2);

    _panel = [[UIView alloc] initWithFrame:CGRectMake(w.safeAreaInsets.left + 8, y, 290, h)];
    _panel.backgroundColor = [UIColor colorWithWhite:0.1 alpha:0.92];
    _panel.layer.cornerRadius = 12;
    _panel.layer.zPosition = 10001;
    _panel.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;

    [self addLabel:@"Прицел" frame:CGRectMake(12, 6, 200, 32)];
    UIButton *x = [UIButton buttonWithType:UIButtonTypeSystem];
    x.frame = CGRectMake(246, 6, 36, 32);
    [x setTitle:@"✕" forState:UIControlStateNormal];
    [x addTarget:self action:@selector(close) forControlEvents:UIControlEventTouchUpInside];
    [_panel addSubview:x];

    [self addSegments:@[@"Точка", @"Полоски", @"Вместе"] key:@"xh_mode" row:1];
    [self addSegments:@[@"🔴", @"🟢", @"🔵", @"🟡", @"⚪️"] key:@"xh_color" row:2];
    [self addSlider:@"Точка" key:@"xh_dot" min:2 max:20 row:3];
    [self addSlider:@"Длина" key:@"xh_len" min:2 max:40 row:4];
    [self addSlider:@"Толщина" key:@"xh_thick" min:1 max:8 row:5];
    [self addSlider:@"Отступ" key:@"xh_gap" min:0 max:30 row:6];
    [self addSlider:@"Видимость" key:@"xh_alpha" min:0.2 max:1 row:7];

    [w addSubview:_panel];
}

- (void)addLabel:(NSString *)text frame:(CGRect)frame {
    UILabel *label = [[UILabel alloc] initWithFrame:frame];
    label.text = text;
    label.textColor = UIColor.whiteColor;
    label.font = [UIFont systemFontOfSize:14];
    [_panel addSubview:label];
}

- (void)addSegments:(NSArray *)items key:(NSString *)key row:(int)row {
    UISegmentedControl *s = [[UISegmentedControl alloc] initWithItems:items];
    s.frame = CGRectMake(10, 8 + row * 36, 270, 30);
    s.selectedSegmentIndex = [NSUserDefaults.standardUserDefaults integerForKey:key];
    s.accessibilityIdentifier = key;
    [s addTarget:self action:@selector(segmentChanged:) forControlEvents:UIControlEventValueChanged];
    [_panel addSubview:s];
}

- (void)addSlider:(NSString *)title key:(NSString *)key min:(float)min max:(float)max row:(int)row {
    [self addLabel:title frame:CGRectMake(12, 8 + row * 36, 90, 30)];
    UISlider *s = [[UISlider alloc] initWithFrame:CGRectMake(106, 8 + row * 36, 172, 30)];
    s.minimumValue = min;
    s.maximumValue = max;
    s.value = [NSUserDefaults.standardUserDefaults floatForKey:key];
    s.accessibilityIdentifier = key;
    [s addTarget:self action:@selector(sliderChanged:) forControlEvents:UIControlEventValueChanged];
    [_panel addSubview:s];
}

- (void)segmentChanged:(UISegmentedControl *)s {
    [NSUserDefaults.standardUserDefaults setInteger:s.selectedSegmentIndex forKey:s.accessibilityIdentifier];
    [self draw];
}

- (void)sliderChanged:(UISlider *)s {
    [NSUserDefaults.standardUserDefaults setFloat:s.value forKey:s.accessibilityIdentifier];
    [self draw];
}

@end

static XHController *controller;

__attribute__((constructor))
static void crosshairInit(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        controller = [XHController new];
        [controller start];
    });
}
