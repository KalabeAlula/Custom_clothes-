-- Create cart_items table if it doesn't exist
CREATE TABLE IF NOT EXISTS public.cart_items (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL,
    product_variant_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1,
    price DECIMAL(10, 2) NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_cart_items_user_id ON public.cart_items(user_id);
CREATE INDEX IF NOT EXISTS idx_cart_items_product_id ON public.cart_items(product_id);
CREATE INDEX IF NOT EXISTS idx_cart_items_product_variant_id ON public.cart_items(product_variant_id);

-- Enable RLS
ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for cart_items
-- Users can manage their own cart items
CREATE POLICY "Users can manage their own cart items"
    ON public.cart_items
    FOR ALL
    TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

-- Admins can manage all cart items
CREATE POLICY "Admins can manage all cart items"
    ON public.cart_items
    FOR ALL
    TO authenticated
    USING (auth.uid() IN (
        SELECT id FROM public.users WHERE role = 'admin' OR role = 'super_admin'
    ))
    WITH CHECK (auth.uid() IN (
        SELECT id FROM public.users WHERE role = 'admin' OR role = 'super_admin'
    ));

-- Add function to update updated_at timestamp automatically
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to update timestamp
CREATE TRIGGER update_cart_items_updated_at
BEFORE UPDATE ON public.cart_items
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

-- Add foreign keys for product and product variant references
DO $$
BEGIN
    -- Check if tables exist before adding foreign keys
    IF EXISTS (SELECT FROM information_schema.tables 
               WHERE table_schema = 'public' 
               AND table_name = 'products') THEN
        
        BEGIN
            ALTER TABLE public.cart_items 
            ADD CONSTRAINT fk_cart_items_product
            FOREIGN KEY (product_id) 
            REFERENCES public.products(id) 
            ON DELETE CASCADE;
        EXCEPTION
            WHEN duplicate_object THEN
                RAISE NOTICE 'Foreign key for products already exists.';
        END;
    END IF;

    IF EXISTS (SELECT FROM information_schema.tables 
               WHERE table_schema = 'public' 
               AND table_name = 'product_variants') THEN
        
        BEGIN
            ALTER TABLE public.cart_items 
            ADD CONSTRAINT fk_cart_items_product_variant
            FOREIGN KEY (product_variant_id) 
            REFERENCES public.product_variants(id) 
            ON DELETE CASCADE;
        EXCEPTION
            WHEN duplicate_object THEN
                RAISE NOTICE 'Foreign key for product_variants already exists.';
        END;
    END IF;
END $$; 