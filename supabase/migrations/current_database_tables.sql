-- WARNING: This schema is for context only and is not meant to be run.
-- Table order and constraints may not be valid for execution.

CREATE TABLE public.cart_items (
  id smallint GENERATED ALWAYS AS IDENTITY NOT NULL,
  quantity integer NOT NULL,
  price double precision NOT NULL,
  product_id integer NOT NULL,
  product_variant_id integer,
  user_id uuid,
  CONSTRAINT cart_items_pkey PRIMARY KEY (id),
  CONSTRAINT cart_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id),
  CONSTRAINT cart_items_product_variant_id_fkey FOREIGN KEY (product_variant_id) REFERENCES public.product_variants(id),
  CONSTRAINT cart_items_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id)
);
CREATE TABLE public.categories (
  id bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
  name text NOT NULL DEFAULT 'not null'::text,
  CONSTRAINT categories_pkey PRIMARY KEY (id)
);
CREATE TABLE public.color_mappings (
  id bigint GENERATED ALWAYS AS IDENTITY NOT NULL UNIQUE,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  color_value bigint NOT NULL,
  color_name text NOT NULL,
  updated_at timestamp without time zone DEFAULT now(),
  CONSTRAINT color_mappings_pkey PRIMARY KEY (id)
);
CREATE TABLE public.contact_messages (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name text NOT NULL,
  email text NOT NULL,
  subject text NOT NULL,
  message text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  is_read boolean NOT NULL DEFAULT false,
  CONSTRAINT contact_messages_pkey PRIMARY KEY (id)
);
CREATE TABLE public.custom_logos (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  order_id uuid,
  file_name text,
  public_url text NOT NULL,
  is_paid boolean NOT NULL,
  created_at timestamp without time zone NOT NULL DEFAULT now(),
  position_x double precision,
  position_y double precision,
  width double precision,
  height double precision,
  CONSTRAINT custom_logos_pkey PRIMARY KEY (id),
  CONSTRAINT custom_logos_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id),
  CONSTRAINT custom_logos_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id)
);
CREATE TABLE public.order_items (
  id integer GENERATED ALWAYS AS IDENTITY NOT NULL,
  order_id uuid NOT NULL,
  name text NOT NULL DEFAULT 'not null'::text,
  price double precision NOT NULL,
  quantity integer NOT NULL,
  product_id integer NOT NULL,
  product_variant_id integer,
  color text NOT NULL,
  CONSTRAINT order_items_pkey PRIMARY KEY (id),
  CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id),
  CONSTRAINT order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id),
  CONSTRAINT order_items_product_variant_id_fkey FOREIGN KEY (product_variant_id) REFERENCES public.product_variants(id)
);
CREATE TABLE public.orders (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid(),
  email text NOT NULL DEFAULT 'not null'::text,
  shipping_address text NOT NULL DEFAULT 'nullable'::text,
  total_price double precision NOT NULL,
  status text NOT NULL DEFAULT 'not null'::text,
  order_date timestamp without time zone NOT NULL UNIQUE,
  payment_status text NOT NULL DEFAULT 'not null'::text,
  chapa_tx_ref text NOT NULL DEFAULT 'not null'::text,
  full_name text NOT NULL DEFAULT 'not null'::text,
  is_large_order boolean DEFAULT false,
  remaining_balance double precision DEFAULT 0,
  total_items integer DEFAULT 0,
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT orders_pkey PRIMARY KEY (id),
  CONSTRAINT orders_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id)
);
CREATE TABLE public.payments (
  user_id uuid NOT NULL DEFAULT auth.uid(),
  amount numeric NOT NULL,
  order_number text NOT NULL DEFAULT 'not null'::text,
  status text NOT NULL DEFAULT 'not null'::text CHECK (status = ANY (ARRAY['pending'::text, 'completed'::text, 'failed'::text, 'refunded'::text, 'cancelled'::text])),
  chapa_tx_ref text NOT NULL DEFAULT 'not null'::text,
  created_at timestamp with time zone NOT NULL,
  order_id uuid NOT NULL,
  payment_method text NOT NULL,
  id integer NOT NULL DEFAULT nextval('payments_id_seq'::regclass),
  updated_at timestamp with time zone,
  tele_birr_tx_ref text,
  metadata jsonb,
  retry_count integer DEFAULT 0 CHECK (retry_count >= 0),
  last_retry_at timestamp with time zone,
  failure_reason text,
  is_verified boolean DEFAULT false,
  CONSTRAINT payments_pkey PRIMARY KEY (id),
  CONSTRAINT payments_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id),
  CONSTRAINT payments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id)
);
CREATE TABLE public.product_variants (
  id integer NOT NULL DEFAULT nextval('product_variants_id_seq'::regclass),
  product_id integer,
  color character varying NOT NULL,
  size character varying NOT NULL,
  stock_quantity integer NOT NULL DEFAULT 0,
  created_at timestamp without time zone DEFAULT now(),
  updated_at timestamp without time zone DEFAULT now(),
  CONSTRAINT product_variants_pkey PRIMARY KEY (id),
  CONSTRAINT product_variants_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id)
);
CREATE TABLE public.products (
  name text NOT NULL,
  description text NOT NULL,
  price numeric NOT NULL,
  sizes text NOT NULL,
  image_url text NOT NULL,
  created_at timestamp with time zone,
  available_colors json NOT NULL,
  stock_quantity integer,
  category_id smallint NOT NULL,
  id integer NOT NULL DEFAULT nextval('products_id_seq'::regclass),
  CONSTRAINT products_pkey PRIMARY KEY (id),
  CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id)
);
CREATE TABLE public.retry_queue (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  operation_type text NOT NULL,
  payment_data jsonb NOT NULL,
  error_message text NOT NULL,
  error_details jsonb,
  retry_count integer DEFAULT 0,
  max_retries integer DEFAULT 3 CHECK (max_retries > 0),
  next_retry_at timestamp with time zone NOT NULL,
  status text DEFAULT 'pending'::text CHECK (status = ANY (ARRAY['pending'::text, 'processing'::text, 'completed'::text, 'failed'::text])),
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT retry_queue_pkey PRIMARY KEY (id)
);
CREATE TABLE public.reviews (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid(),
  rating integer NOT NULL,
  review text NOT NULL DEFAULT 'not null'::text,
  created_at timestamp with time zone NOT NULL,
  product_id integer NOT NULL,
  is_verified_purchase boolean DEFAULT false,
  helpful_votes integer DEFAULT 0,
  CONSTRAINT reviews_pkey PRIMARY KEY (id),
  CONSTRAINT reviews_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id),
  CONSTRAINT reviews_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id)
);
CREATE TABLE public.users (
  id uuid NOT NULL DEFAULT auth.uid(),
  fullname text,
  email text UNIQUE,
  phone character varying UNIQUE,
  address text,
  created_at timestamp without time zone NOT NULL,
  role text,
  last_login timestamp without time zone,
  CONSTRAINT users_pkey PRIMARY KEY (id)
);