#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

static const CGFloat kSize = 6.0;   // диаметр точки
static CALayer *dot;

static UIWindow *gameWindow(void) {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class]) continue;
        for (UIWindow *w in ((UIWindowScene *)scene).windows)
            if (w.isKeyWindow) return w;
    }
    return nil;
}

static void updateDot(void) {
    UIWindow *w = gameWindow();
    if (!w) return;

    if (!dot) {
        dot = [CALayer layer];
        dot.bounds = CGRectMake(0, 0, kSize, kSize);
        dot.cornerRadius = kSize / 2;
        dot.backgroundColor = UIColor.redColor.CGColor;  // цвет
        dot.zPosition = 10000;
    }

    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    if (dot.superlayer != w.layer) [w.layer addSublayer:dot];
    dot.position = CGPointMake(CGRectGetMidX(w.bounds), CGRectGetMidY(w.bounds));
    [CATransaction commit];
}

__attribute__((constructor))
static void crosshairInit(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *t) {
            updateDot();
        }];
    });
}
