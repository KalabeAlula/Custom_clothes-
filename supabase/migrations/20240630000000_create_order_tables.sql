-- Create orders table
CREATE TABLE IF NOT EXISTS public.orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID,
    status TEXT NOT NULL CHECK (status IN ('pending', 'processing', 'completed', 'cancelled')),
    total_amount DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL,
    shipping_cost DECIMAL(10, 2) NOT NULL,
    tax DECIMAL(10, 2) NOT NULL,
    currency TEXT NOT NULL,
    shipping_method TEXT NOT NULL,
    payment_method TEXT NOT NULL,
    payment_status TEXT NOT NULL,
    transaction_id TEXT,
    customer_name TEXT NOT NULL,
    customer_email TEXT NOT NULL,
    customer_phone TEXT,
    shipping_address TEXT NOT NULL,
    shipping_city TEXT NOT NULL,
    shipping_state TEXT,
    shipping_postal_code TEXT NOT NULL,
    shipping_country TEXT NOT NULL,
    notes TEXT,
    cancellation_reason TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

-- Create order_items table
CREATE TABLE IF NOT EXISTS public.order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
    product_id UUID,
    product_name TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    total_price DECIMAL(10, 2) NOT NULL,
    size TEXT,
    color TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

-- Create order_logos table
CREATE TABLE IF NOT EXISTS public.order_logos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
    file_name TEXT NOT NULL,
    file_type TEXT NOT NULL,
    url TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

-- Create indexes for better performance
CREATE INDEX idx_orders_customer_id ON public.orders(customer_id);
CREATE INDEX idx_orders_created_at ON public.orders(created_at DESC);
CREATE INDEX idx_order_items_order_id ON public.order_items(order_id);
CREATE INDEX idx_order_logos_order_id ON public.order_logos(order_id);

-- RLS setup
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_logos ENABLE ROW LEVEL SECURITY;

-- Create policies for order data
-- Admin can do everything
CREATE POLICY "Allow admins to manage orders" 
    ON public.orders 
    FOR ALL
    TO authenticated
    USING (auth.uid() IN (
        SELECT id FROM public.users WHERE role = 'admin' OR role = 'super_admin'
    ))
    WITH CHECK (auth.uid() IN (
        SELECT id FROM public.users WHERE role = 'admin' OR role = 'super_admin'
    ));

-- Users can only see and create their own orders
CREATE POLICY "Users can view their own orders" 
    ON public.orders 
    FOR SELECT
    TO authenticated
    USING (customer_id = auth.uid());

CREATE POLICY "Users can create their own orders" 
    ON public.orders 
    FOR INSERT
    TO authenticated
    WITH CHECK (customer_id = auth.uid());

-- Similar policies for order items
CREATE POLICY "Allow admins to manage order items" 
    ON public.order_items 
    FOR ALL
    TO authenticated
    USING (auth.uid() IN (
        SELECT id FROM public.users WHERE role = 'admin' OR role = 'super_admin'
    ))
    WITH CHECK (auth.uid() IN (
        SELECT id FROM public.users WHERE role = 'admin' OR role = 'super_admin'
    ));

CREATE POLICY "Users can view their own order items" 
    ON public.order_items 
    FOR SELECT
    TO authenticated
    USING (order_id IN (
        SELECT id FROM public.orders WHERE customer_id = auth.uid()
    ));

-- Similar policies for order logos
CREATE POLICY "Allow admins to manage order logos" 
    ON public.order_logos 
    FOR ALL
    TO authenticated
    USING (auth.uid() IN (
        SELECT id FROM public.users WHERE role = 'admin' OR role = 'super_admin'
    ))
    WITH CHECK (auth.uid() IN (
        SELECT id FROM public.users WHERE role = 'admin' OR role = 'super_admin'
    ));

CREATE POLICY "Users can view their own order logos" 
    ON public.order_logos 
    FOR SELECT
    TO authenticated
    USING (order_id IN (
        SELECT id FROM public.orders WHERE customer_id = auth.uid()
    )); 