# Cart Troubleshooting Guide

## Current Status

- The `cart_items` table exists in your Supabase database
- The schema includes:
  - id (smallint, PRIMARY KEY)
  - user_id (uuid, NULLABLE)
  - product_id (integer, NOT NULL)
  - product_variant_id (integer, NULLABLE)
  - quantity (integer, NOT NULL)
  - price (double precision, NOT NULL)

## Potential Issues and Fixes

### 1. Permissions/Row Level Security

Check if the RLS policies are properly configured for the cart_items table:

1. Log in to your Supabase dashboard
2. Go to Authentication > Policies
3. Find the `cart_items` table
4. Ensure there's a policy that allows authenticated users to:
   - SELECT their own cart items (where user_id = auth.uid())
   - INSERT new cart items (with user_id = auth.uid())
   - UPDATE their cart items (where user_id = auth.uid())
   - DELETE their cart items (where user_id = auth.uid())

If these policies don't exist, add them using this SQL:

```sql
-- Enable RLS if not already enabled
ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;

-- Users can manage their own cart items
CREATE POLICY "Users can manage their own cart items"
    ON public.cart_items
    FOR ALL
    TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());
```

### 2. Foreign Key Relationships

Make sure the foreign key relationships are correctly set up:

```sql
-- Add foreign keys if they don't exist
ALTER TABLE IF EXISTS public.cart_items
    ADD CONSTRAINT fk_cart_items_user
    FOREIGN KEY (user_id)
    REFERENCES auth.users(id)
    ON DELETE CASCADE;

ALTER TABLE IF EXISTS public.cart_items
    ADD CONSTRAINT fk_cart_items_product
    FOREIGN KEY (product_id)
    REFERENCES public.products(id)
    ON DELETE CASCADE;

ALTER TABLE IF EXISTS public.cart_items
    ADD CONSTRAINT fk_cart_items_product_variant
    FOREIGN KEY (product_variant_id)
    REFERENCES public.product_variants(id)
    ON DELETE CASCADE;
```

### 3. Code Updates

The code has been updated to:

- Use 'price' instead of 'custom_price' in the database
- Handle the schema differences between the expected and actual database structure
- Add better error logging

### 4. Authentication Issues

Ensure users are properly authenticated before attempting to add items to the cart:

1. Check that `Supabase.instance.client.auth.currentUser` is not null
2. Make sure the user ID being passed to cart functions is a valid UUID
3. Verify the user has proper permissions in your Supabase project

### 5. Testing Steps

To verify the fix:

1. Make sure you're logged in to the application
2. Open browser developer tools (F12) and go to the Console tab
3. Try adding an item to your cart
4. Look for these log messages:
   - "Adding to cart - User: [your-user-id]..."
   - "Insert data: {...}"
   - "Insert successful, response: {...}"

If you see any error messages, they will provide clues about what's still wrong.

### 6. Database Query Testing

You can manually test the cart table with these SQL queries in Supabase:

```sql
-- View all cart items for testing
SELECT * FROM cart_items;

-- Insert a test cart item (replace with valid IDs)
INSERT INTO cart_items (user_id, product_id, product_variant_id, quantity, price)
VALUES ('your-user-id', 1, 1, 1, 100.0);

-- Check if it was inserted
SELECT * FROM cart_items WHERE user_id = 'your-user-id';
```

If these manual queries work but the app still fails, the issue is likely in the application code or authentication flow.
