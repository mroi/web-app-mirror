import Foundation

// The URL the WebView opens through the local proxy.
let startingURL = URL(string: "http://127.0.0.1:8080/example.com/")!

// Upstream origins the proxy forwards to. Requests for other origins are rejected.
let proxyOrigins: Set<String> = [
	"example.com"
]

// Optional Common Name of the Keychain identity used to serve the proxy via HTTPS.
let proxyCertificateCommonName: String? = nil

// Origins allowed to access proxied resources through CORS.
let corsAllowedOrigins: Set<String>()

// Custom CSS and JavaScript files in Sources/WebAppMirror/Resources to inject.
let userCSSFiles = Array<String>()
let userJavaScriptFiles = Array<String>()

// Host-qualified URL prefixes to cache, in the form "<host>/<path prefix>".
let cachePrefixes = [
	"example.com/assets/",
	"example.com/static/"
]

// If false, cache hits are served from disk. If true, always re-fetch from origin (still updates cache).
let alwaysRefetchCache = true

func shouldCache(url: URL) -> Bool {
	guard let host = url.host() else { return false }
	let hostAndPath = host + url.path
	return cachePrefixes.contains { hostAndPath.hasPrefix($0) }
}

// Applied to every response body before it is sent to the client. Customize this to fix URLs.
func bodyFixup(_ data: Data, url: URL, contentType: String?) -> Data {
	// rewrite CSS url(/<path>) to url(/<host>/<path>) so they correctly load through the proxy
	let isCSS = url.pathExtension.lowercased() == "css" || contentType?.hasPrefix("text/css") == true
	guard isCSS, let host = url.host(), let css = String(data: data, encoding: .utf8) else {
		return data
	}
	let rewritten = css.replacing(#/url\(\s*(["']?)/(?!/)/#) { match in
		"url(\(match.1)/\(host)/"
	}
	return Data(rewritten.utf8)
}
