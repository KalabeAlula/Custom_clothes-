-- Create contact_messages table
CREATE TABLE IF NOT EXISTS public.contact_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    subject TEXT NOT NULL,
    message TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
    is_read BOOLEAN DEFAULT FALSE NOT NULL
);

-- Set up row level security
ALTER TABLE public.contact_messages ENABLE ROW LEVEL SECURITY;

-- Create policies
-- Allow all users to insert (create contact messages)
CREATE POLICY "Allow users to insert contact messages" 
    ON public.contact_messages 
    FOR INSERT
    TO authenticated, anon
    WITH CHECK (true);

-- Allow only admins to select (view contact messages)
CREATE POLICY "Allow admins to select contact messages" 
    ON public.contact_messages 
    FOR SELECT
    TO authenticated
    USING (auth.uid() IN (
        SELECT id FROM public.users WHERE role = 'admin' OR role = 'super_admin'
    ));

-- Allow only admins to update contact messages (mark as read)
CREATE POLICY "Allow admins to update contact messages" 
    ON public.contact_messages 
    FOR UPDATE
    TO authenticated
    USING (auth.uid() IN (
        SELECT id FROM public.users WHERE role = 'admin' OR role = 'super_admin'
    ))
    WITH CHECK (auth.uid() IN (
        SELECT id FROM public.users WHERE role = 'admin' OR role = 'super_admin'
    ));

-- Create index on created_at for efficient ordering
CREATE INDEX idx_contact_messages_created_at ON public.contact_messages (created_at DESC); 