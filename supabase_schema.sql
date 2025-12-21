-- Create the orders table
CREATE TABLE public.orders (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    buyer_id UUID REFERENCES auth.users(id) NOT NULL,
    seller_id UUID REFERENCES auth.users(id) NOT NULL, -- Assuming sellers are also users
    product_id UUID REFERENCES public.products(id) NOT NULL,
    amount NUMERIC NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending_payment' CHECK (status IN ('pending_payment', 'escrow', 'completed', 'cancelled')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Enable Row Level Security
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

-- Policy: Users can see orders where they are the buyer or the seller
CREATE POLICY "Users can view their own orders" ON public.orders
    FOR SELECT
    USING (auth.uid() = buyer_id OR auth.uid() = seller_id);

-- Policy: Buyers can insert orders (start a purchase)
CREATE POLICY "Buyers can create orders" ON public.orders
    FOR INSERT
    WITH CHECK (auth.uid() = buyer_id);

-- Policy: Buyers can update their orders (e.g. to confirm receipt)
-- In a real app, you'd want strictly defined transitions via database functions,
-- but for this demo, allowing update is sufficient.
CREATE POLICY "Users can update their own orders" ON public.orders
    FOR UPDATE
    USING (auth.uid() = buyer_id OR auth.uid() = seller_id);
