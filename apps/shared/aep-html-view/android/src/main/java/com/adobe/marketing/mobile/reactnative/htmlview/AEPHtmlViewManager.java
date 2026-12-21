package com.adobe.marketing.mobile.reactnative.htmlview;

import android.graphics.Color;
import android.webkit.WebResourceRequest;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import androidx.annotation.NonNull;

import com.facebook.react.uimanager.SimpleViewManager;
import com.facebook.react.uimanager.ThemedReactContext;
import com.facebook.react.uimanager.annotations.ReactProp;

/** Display-only WebView: JavaScript disabled, link navigation blocked. */
public class AEPHtmlViewManager extends SimpleViewManager<WebView> {
    static final String REACT_CLASS = "AEPHtmlView";

    @NonNull
    @Override
    public String getName() {
        return REACT_CLASS;
    }

    @NonNull
    @Override
    protected WebView createViewInstance(@NonNull ThemedReactContext context) {
        WebView webView = new WebView(context);
        webView.getSettings().setJavaScriptEnabled(false);
        webView.getSettings().setAllowFileAccess(false);
        webView.getSettings().setAllowContentAccess(false);
        webView.setBackgroundColor(Color.TRANSPARENT);
        webView.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                return true;
            }
        });
        return webView;
    }

    @ReactProp(name = "html")
    public void setHtml(WebView view, String html) {
        String current = (String) view.getTag();
        if (html == null || html.equals(current)) {
            return;
        }
        view.setTag(html);
        view.loadDataWithBaseURL(null, html, "text/html", "UTF-8", null);
    }

    @ReactProp(name = "textZoom", defaultInt = 100)
    public void setTextZoom(WebView view, int textZoom) {
        view.getSettings().setTextZoom(textZoom);
    }
}
