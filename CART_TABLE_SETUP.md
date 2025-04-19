# Cart Table Setup

## Issue

The cart functionality isn't working because the `cart_items` table doesn't exist in the Supabase database. When users click "Add to Cart", the application attempts to insert items into a non-existent table.

## Solution

A SQL migration file has been created to set up the `cart_items` table with proper foreign key relationships and Row Level Security (RLS) policies.

## How to Apply the Migration

1. Log in to your Supabase dashboard (https://app.supabase.com)
2. Select your project
3. Go to the SQL Editor section
4. Create a new query
5. Copy and paste the contents of the `supabase/migrations/20240715000000_create_cart_tables.sql` file into the editor
6. Run the query to create the table and set up all required relationships and policies

Alternatively, you can use the Supabase CLI to apply the migration:

```bash
# Install Supabase CLI if not already installed
npm install -g supabase

# Link to your Supabase project
supabase link --project-ref your-project-ref

# Apply the migration
supabase db push
```

## Verifying the Setup

After applying the migration:

1. Go to the "Table Editor" in your Supabase dashboard
2. You should see a new `cart_items` table
3. Check that the Row Level Security (RLS) policies are correctly applied:
   - Go to "Authentication" > "Policies"
   - Find the `cart_items` table and verify it has the policies defined in the migration

## Testing

1. Restart your application
2. Log in with a valid user account
3. Navigate to a product and click "Add to Cart"
4. Check the browser console logs for any error messages
5. Verify that items appear in the cart

If everything is working correctly, you should see a successful response when adding items to the cart, and they should show up in the cart drawer/page.
