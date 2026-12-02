package com.hottogether.game;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.webkit.JavascriptInterface;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Toast;
import java.io.ByteArrayInputStream;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;

public final class MainActivity extends Activity {
    private static final String HOME = "https://appassets.androidplatform.net/index.html";
    private WebView web;
    private ValueCallback<Uri[]> picker;
    private String pendingSave;
    private static final int IMPORT = 71, EXPORT = 72;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        web = new WebView(this);
        setContentView(web);
        web.getSettings().setJavaScriptEnabled(true);
        web.getSettings().setDomStorageEnabled(true);
        web.getSettings().setAllowFileAccess(false);
        web.getSettings().setAllowContentAccess(true);
        web.getSettings().setBlockNetworkLoads(true);
        web.getSettings().setJavaScriptCanOpenWindowsAutomatically(false);
        web.addJavascriptInterface(new SaveBridge(), "HotTogetherAndroid");
        web.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                return !HOME.equals(request.getUrl().toString());
            }
            @Override public WebResourceResponse shouldInterceptRequest(WebView view, WebResourceRequest request) {
                try {
                    if (HOME.equals(request.getUrl().toString())) {
                        return new WebResourceResponse("text/html", "UTF-8", getAssets().open("index.html"));
                    }
                } catch (Exception ignored) {}
                return new WebResourceResponse("text/plain", "UTF-8", 403, "Blocked", java.util.Collections.emptyMap(),
                        new ByteArrayInputStream(new byte[0]));
            }
        });
        web.setWebChromeClient(new WebChromeClient() {
            @Override public boolean onShowFileChooser(WebView view, ValueCallback<Uri[]> callback, FileChooserParams params) {
                if (picker != null) picker.onReceiveValue(null);
                picker = callback;
                Intent i = new Intent(Intent.ACTION_OPEN_DOCUMENT);
                i.addCategory(Intent.CATEGORY_OPENABLE);
                i.setType("application/json");
                try { startActivityForResult(i, IMPORT); }
                catch (Exception e) { picker.onReceiveValue(null); picker = null; }
                return true;
            }
        });
        web.loadUrl(HOME);
    }

    private final class SaveBridge {
        @JavascriptInterface public void exportSave(String data) {
            if (data == null || data.length() > 100000) return;
            runOnUiThread(() -> {
                if (pendingSave != null) return;
                pendingSave = data;
                Intent i = new Intent(Intent.ACTION_CREATE_DOCUMENT);
                i.addCategory(Intent.CATEGORY_OPENABLE);
                i.setType("application/json");
                i.putExtra(Intent.EXTRA_TITLE, "hot-together-save.json");
                try { startActivityForResult(i, EXPORT); }
                catch (Exception e) { pendingSave = null; Toast.makeText(MainActivity.this, "Export unavailable", Toast.LENGTH_SHORT).show(); }
            });
        }
    }

    @Override protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        Uri uri = resultCode == RESULT_OK && data != null ? data.getData() : null;
        if (requestCode == IMPORT && picker != null) {
            picker.onReceiveValue(uri == null ? null : new Uri[]{uri});
            picker = null;
        } else if (requestCode == EXPORT) {
            String payload = pendingSave;
            pendingSave = null;
            if (uri != null && payload != null) {
                try (OutputStream out = getContentResolver().openOutputStream(uri, "wt")) {
                    if (out == null) throw new IllegalStateException("Cannot open destination");
                    out.write(payload.getBytes(StandardCharsets.UTF_8));
                    Toast.makeText(this, "Save exported", Toast.LENGTH_SHORT).show();
                } catch (Exception e) { Toast.makeText(this, "Export failed", Toast.LENGTH_SHORT).show(); }
            }
        }
    }

    @Override protected void onPause() {
        web.evaluateJavascript("collect();save();", null);
        web.onPause();
        super.onPause();
    }
    @Override protected void onResume() {
        super.onResume();
        if (web != null) {
            web.onResume();
            web.evaluateJavascript("if(typeof collect==='function'){collect();save();render();}", null);
        }
    }
    @Override protected void onDestroy() {
        if (picker != null) picker.onReceiveValue(null);
        web.removeJavascriptInterface("HotTogetherAndroid");
        web.destroy();
        super.onDestroy();
    }
}
