#import "AEPHtmlView.h"

@interface AEPHtmlView () <WKNavigationDelegate>
@end

@implementation AEPHtmlView

- (instancetype)initWithFrame:(CGRect)frame {
  WKWebViewConfiguration *config = [WKWebViewConfiguration new];
  config.defaultWebpagePreferences.allowsContentJavaScript = NO;
  if (self = [super initWithFrame:frame configuration:config]) {
    self.navigationDelegate = self;
    self.opaque = NO;
    self.backgroundColor = UIColor.clearColor;
    self.scrollView.backgroundColor = UIColor.clearColor;
  }
  return self;
}

- (void)setHtml:(NSString *)html {
  if ([_html isEqualToString:html] || (_html == nil && html == nil)) {
    return;
  }
  _html = [html copy];
  // Wrap fragments with a viewport so content scales like a mobile page.
  NSString *doc = [NSString stringWithFormat:@"<html><head><meta name='viewport' content='width=device-width, initial-scale=1'></head><body>%@</body></html>", _html ?: @""];
  [self loadHTMLString:doc baseURL:nil];
}

- (void)webView:(WKWebView *)webView
    decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction
                    decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
  // Allow only the initial HTML load; block link taps and redirects.
  decisionHandler(navigationAction.navigationType == WKNavigationTypeOther ? WKNavigationActionPolicyAllow
                                                                          : WKNavigationActionPolicyCancel);
}

@end
