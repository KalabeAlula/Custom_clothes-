# Google Logo Asset

## Current Implementation

The `GoogleAuthButton` widget currently references `assets/google_logo.png` for the Google logo. If this asset is not found, it falls back to a generic icon.

## Adding the Google Logo

To add the official Google logo:

1. Download the Google logo from [Google Brand Resources](https://about.google/brand-resources/)
2. Use the "G" logo (colored version)
3. Save it as `google_logo.png` in the `assets/` directory
4. Ensure it's a PNG with transparent background
5. Recommended size: 24x24 pixels or larger (will be scaled to 24x24)

## Alternative: Use Icon Instead

If you prefer not to use an image asset, you can modify the `GoogleAuthButton` widget to use a text-based "G" or a different icon:

```dart
// Replace the Image.asset widget with:
Container(
  width: 24,
  height: 24,
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(2),
  ),
  child: Center(
    child: Text(
      'G',
      style: GoogleFonts.roboto(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF4285F4), // Google blue
      ),
    ),
  ),
),
```

## Google Branding Guidelines

When using the Google logo, follow these guidelines:

1. **Don't modify the logo**: Use the official colors and proportions
2. **Maintain clear space**: Keep adequate spacing around the logo
3. **Use on appropriate backgrounds**: The colored logo works best on white/light backgrounds
4. **Follow button guidelines**: Use Google's recommended button styles

See [Google Sign-In Branding Guidelines](https://developers.google.com/identity/branding-guidelines) for more details.

## Current Fallback

The current implementation uses `Icons.g_mobiledata` as a fallback if the image is not found. This provides a functional button even without the asset file.
