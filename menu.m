#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>

static UIView *panel;
static UIButton *badge;
static UITextView *report;
static NSString *last;
static BOOL announced = NO;
static UIColor *color(CGFloat r, CGFloat g, CGFloat b) { return [UIColor colorWithRed:r green:g blue:b alpha:0.97]; }
@interface LEMMenuTarget : NSObject
- (void)toggle;
- (void)scan;
- (void)copyReport;
@end
static LEMMenuTarget *target;
@implementation LEMMenuTarget
- (void)toggle {
 panel.hidden = !panel.hidden;
 if (!panel.hidden) {
  [panel.superview bringSubviewToFront:panel];
  [badge.superview bringSubviewToFront:badge];
  [self scan];
 }
}
- (void)scan {
 report.text = @"Đang kiểm tra...";
 dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY,0), ^{
  @autoreleasepool {
   NSString *path = [[[NSBundle mainBundle] bundlePath] stringByAppendingPathComponent:@"Data/Raw/LuaScripts/Module/Fight/GameFormula_HF.bytes"];
   NSData *base = [NSData dataWithContentsOfFile:path];
   NSMutableString *s = [NSMutableString stringWithString:@"LEM V4.2 · CHẨN ĐOÁN\n"];
   [s appendFormat:@"Hotfix trong IPA: %@\n", base ? [NSString stringWithFormat:@"%lu byte",(unsigned long)base.length] : @"Không tìm thấy"];
   NSUInteger count=0, matches=0; BOOL truncated=NO;
   for (NSString *folder in @[@"Library",@"Documents"]) {
    NSString *dir=[NSHomeDirectory() stringByAppendingPathComponent:folder];
    NSDirectoryEnumerator *en=[[NSFileManager defaultManager] enumeratorAtPath:dir];
    for (NSString *rel in en) {
     if (++count>25000) { truncated=YES; break; }
     if ([rel.lastPathComponent isEqualToString:@"GameFormula_HF.bytes"]) {
      NSData *d=[NSData dataWithContentsOfFile:[dir stringByAppendingPathComponent:rel]];
      matches++;
      if(matches<=3) [s appendFormat:@"Cache #%lu: %lu B · %@\n",(unsigned long)matches,(unsigned long)d.length,(!base||!d)?@"Không so sánh được":([d isEqualToData:base]?@"trùng IPA":@"khác IPA")];
     }
    }
    if(truncated) break;
   }
   if (!matches) [s appendString:@"Không thấy hotfix rời trong cache.\n"];
   [s appendFormat:@"Đã dò %lu mục%@.\n",(unsigned long)count,truncated?@" (giới hạn)":@""];
   [s appendString:@"One Hit / God Mode: chưa triển khai.\nKhông chứng minh hàm đã chạy."];
   dispatch_async(dispatch_get_main_queue(), ^{ last=[s copy]; report.text=last; });
  }
 });
}
- (void)copyReport { if(last) [UIPasteboard generalPasteboard].string=last; }
@end
static UIButton *button(UIView *v, CGRect f, NSString *title, SEL action) {
 UIButton *b=[UIButton buttonWithType:UIButtonTypeSystem];
 b.frame=f; [b setTitle:title forState:UIControlStateNormal]; [b setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
 b.titleLabel.font=[UIFont boldSystemFontOfSize:13]; b.backgroundColor=color(.12,.35,.48); b.layer.cornerRadius=10;
 [b addTarget:target action:action forControlEvents:UIControlEventTouchUpInside]; [v addSubview:b]; return b;
}
static void install(void) {
 UIWindow *w=nil;
 for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
  if (![scene isKindOfClass:UIWindowScene.class]) continue;
  for (UIWindow *candidate in ((UIWindowScene *)scene).windows) if(candidate.isKeyWindow){w=candidate;break;}
  if(w)break;
 }
 if (!w) w=UIApplication.sharedApplication.keyWindow;
 if (!w) {
  for (UIWindow *candidate in UIApplication.sharedApplication.windows) {
   if (!candidate.hidden && candidate.alpha > 0.01 && candidate.bounds.size.width >= 200 && candidate.windowLevel == UIWindowLevelNormal) { w=candidate; break; }
  }
 }
 if (badge && badge.superview == w) {
  [w bringSubviewToFront:panel]; [w bringSubviewToFront:badge]; return;
 }
 if (badge) { [panel removeFromSuperview]; [badge removeFromSuperview]; panel=nil; badge=nil; }
 if(!w||w.bounds.size.width<200||w.bounds.size.height<150) return;
 target=[LEMMenuTarget new]; CGRect bounds=w.bounds;
 CGFloat width=MIN(310,bounds.size.width-24), height=MIN(300,bounds.size.height-24);
 panel=[[UIView alloc] initWithFrame:CGRectMake((bounds.size.width-width)/2,(bounds.size.height-height)/2,width,height)];
 panel.backgroundColor=color(.045,.09,.14);panel.layer.cornerRadius=15;panel.clipsToBounds=YES;
 panel.autoresizingMask=UIViewAutoresizingFlexibleLeftMargin|UIViewAutoresizingFlexibleRightMargin|UIViewAutoresizingFlexibleTopMargin|UIViewAutoresizingFlexibleBottomMargin;
 [w addSubview:panel];
 UILabel *title=[[UILabel alloc] initWithFrame:CGRectMake(14,8,width-85,30)];title.text=@"LEM V4.2 • TEST";title.textColor=UIColor.whiteColor;title.font=[UIFont boldSystemFontOfSize:18];[panel addSubview:title];
 button(panel,CGRectMake(width-64,8,52,30),@"Đóng",@selector(toggle));
 report=[[UITextView alloc] initWithFrame:CGRectMake(12,44,width-24,height-100)];report.editable=NO;report.backgroundColor=UIColor.clearColor;report.textColor=UIColor.whiteColor;report.font=[UIFont systemFontOfSize:13];[panel addSubview:report];
 button(panel,CGRectMake(12,height-46,(width-36)/2,35),@"Kiểm tra",@selector(scan));button(panel,CGRectMake(width/2+6,height-46,(width-36)/2,35),@"Sao chép log",@selector(copyReport));
 panel.hidden=YES;
 badge=button(w,CGRectMake(16,MAX(16,w.safeAreaInsets.top+12),78,40),@"LEM 4.2",@selector(toggle));badge.autoresizingMask=UIViewAutoresizingFlexibleRightMargin|UIViewAutoresizingFlexibleBottomMargin;
 if (!announced) { announced=YES; panel.hidden=NO; report.text=@"Thư viện LEM V4.2 đã chạy.\nBấm Kiểm tra để xem báo cáo."; NSLog(@"[LEM 4.2] Diagnostic UI attached"); }
}
__attribute__((constructor)) static void start(void) {
 NSLog(@"[LEM 4.2] Diagnostic library loaded");
 dispatch_async(dispatch_get_main_queue(), ^{ install(); NSTimer *timer=[NSTimer timerWithTimeInterval:2.0 repeats:YES block:^(NSTimer *t){ install(); }]; [[NSRunLoop mainRunLoop] addTimer:timer forMode:NSRunLoopCommonModes]; });
}
