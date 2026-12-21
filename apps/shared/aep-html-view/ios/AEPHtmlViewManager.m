#import <React/RCTViewManager.h>
#import "AEPHtmlView.h"

@interface AEPHtmlViewManager : RCTViewManager
@end

@implementation AEPHtmlViewManager

RCT_EXPORT_MODULE(AEPHtmlView)

- (UIView *)view {
  return [AEPHtmlView new];
}

RCT_EXPORT_VIEW_PROPERTY(html, NSString)

// Accepted for API parity with Android; WKWebView text scaling is not adjusted.
RCT_CUSTOM_VIEW_PROPERTY(textZoom, NSNumber, AEPHtmlView) {}

@end
