# Bug Explanation

The issue was found in the `HttpClient.request()` method.  
The original implementation refreshed the OAuth2 token only when the token was missing or when an existing `OAuth2Token` instance had expired.

However, one of the tests assigns `oauth2Token` to a plain object:

```ts
{ accessToken: "stale", expiresAt: 0 }
```

Even though this object has the same structure as an `OAuth2Token`, it is **not an actual instance of the `OAuth2Token` class**. Because of this, the original logic did not treat it as an invalid token and therefore did not refresh it.

As a result, the request could proceed without a properly validated token, which caused the `Authorization` header to be incorrect and the test to fail.

---

# Fix

The condition in the `request()` method was updated to ensure that the token is both **a valid instance of `OAuth2Token`** and **not expired**:

```ts
if (!(this.oauth2Token instanceof OAuth2Token) || this.oauth2Token.expired) {
  this.refreshOAuth2();
}
```

This change ensures that if the token is:

- missing
- not an instance of `OAuth2Token`
- expired

the client will refresh the token before making the request.

---

# Why This Works

The updated logic guarantees that only proper `OAuth2Token` instances are used for authentication. If the stored token is a plain object, `null`, or an expired token, the client refreshes it and retrieves a new valid token before sending the request.

This ensures that the `Authorization` header is always constructed using a valid access token.

---

# Edge Case Not Covered

The current tests do not cover a situation where a valid `OAuth2Token` instance exists but the `accessToken` value itself is invalid or malformed.

Examples include:

- the token string is empty (`""`)
- the token contains invalid characters
- the token value is corrupted or incomplete

In these cases, the object would still pass the `instanceof OAuth2Token` check, but the token itself might still fail authentication when sent to the API.

Handling this scenario would require additional validation of the token value before using it in the request.