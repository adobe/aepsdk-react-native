#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>

NS_ASSUME_NONNULL_BEGIN

/// Display-only WKWebView: JavaScript disabled, link navigation blocked.
@interface AEPHtmlView : WKWebView

@property(nonatomic, copy, nullable) NSString *html;

@end

NS_ASSUME_NONNULL_END
