--
-- PostgreSQL database dump
--

\restrict ZKZlVVo1oNzYgi6F2hs6aSry0t1b98j4M1V7JLtX8hQ2GgSgMqrXb0VbGYV8mPo

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: admin; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA admin;


--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

-- *not* creating schema, since initdb creates it


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS '';


--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: enum_Products_category; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."enum_Products_category" AS ENUM (
    'BREAKFAST',
    'LUNCH',
    'DINNER',
    'SNACK',
    'DRINK',
    'DESSERT'
);


--
-- Name: enum_addresses_label; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_addresses_label AS ENUM (
    'HOME',
    'WORK',
    'FRIENDS & FAMILY',
    'OTHER'
);


--
-- Name: enum_coupon_redemptions_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_coupon_redemptions_status AS ENUM (
    'ACTIVE',
    'VOIDED'
);


--
-- Name: enum_coupons_discountType; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."enum_coupons_discountType" AS ENUM (
    'FLAT',
    'PERCENT',
    'FREE_DELIVERY',
    'PERCENT_FREE_DELIVERY'
);


--
-- Name: enum_coupons_discount_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_coupons_discount_type AS ENUM (
    'FLAT',
    'PERCENT',
    'FREE_DELIVERY',
    'PERCENT_FREE_DELIVERY'
);


--
-- Name: enum_coupons_scope; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_coupons_scope AS ENUM (
    'GLOBAL',
    'KITCHEN',
    'USER',
    'PROMOTER'
);


--
-- Name: enum_deliveries_payment_mode; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_deliveries_payment_mode AS ENUM (
    'ONLINE',
    'COD'
);


--
-- Name: enum_deliveries_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_deliveries_status AS ENUM (
    'AVAILABLE',
    'ASSIGNED',
    'PICKED_UP',
    'DELIVERED',
    'CANCELLED'
);


--
-- Name: enum_delivery_status_logs_actor_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_delivery_status_logs_actor_type AS ENUM (
    'DRIVER',
    'SYSTEM',
    'ADMIN'
);


--
-- Name: enum_driver_documents_doc_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_driver_documents_doc_type AS ENUM (
    'LICENSE',
    'RC',
    'PAN',
    'AADHAAR',
    'PHOTO',
    'LIVE_PHOTO'
);


--
-- Name: enum_driver_documents_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_driver_documents_status AS ENUM (
    'PENDING',
    'VERIFIED',
    'REJECTED'
);


--
-- Name: enum_drivers_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_drivers_status AS ENUM (
    'PENDING',
    'ACTIVE',
    'SUSPENDED',
    'INACTIVE'
);


--
-- Name: enum_kitchen_users_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_kitchen_users_role AS ENUM (
    'kitchen_default',
    'staff',
    'manager'
);


--
-- Name: enum_login_history_failure_reason; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_login_history_failure_reason AS ENUM (
    'invalid_password',
    'unknown_code',
    'account_locked',
    'rate_limited'
);


--
-- Name: enum_login_history_session_end_reason; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_login_history_session_end_reason AS ENUM (
    'logout',
    'kicked_by_new_login',
    'force_reset_by_ops',
    'expired'
);


--
-- Name: enum_orders_cancelled_by; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_orders_cancelled_by AS ENUM (
    'USER',
    'ADMIN',
    'SYSTEM',
    'KITCHEN'
);


--
-- Name: enum_orders_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_orders_status AS ENUM (
    'PENDING',
    'PLACED',
    'CONFIRMED',
    'PREPARING',
    'PREPARED',
    'OUT_FOR_DELIVERY',
    'DELIVERED',
    'CANCELLED',
    'REFUNDED'
);


--
-- Name: enum_payments_method; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_payments_method AS ENUM (
    'RAZORPAY',
    'COD'
);


--
-- Name: enum_payments_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_payments_status AS ENUM (
    'PENDING',
    'PROCESSING',
    'PAID',
    'FAILED',
    'REFUNDED',
    'CANCELLED',
    'EXPIRED',
    'REFUND_PENDING',
    'REFUND_FAILED'
);


--
-- Name: enum_products_category; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_products_category AS ENUM (
    'BREAKFAST',
    'LUNCH',
    'DINNER',
    'SNACK',
    'DRINK',
    'DESSERT',
    'BOWLS',
    'SALADS',
    'BURGERS',
    'WRAPS',
    'SNACKS',
    'MEAL KITS',
    'BEAVRAGES',
    'DESSERTS',
    'SIDES'
);


--
-- Name: enum_products_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_products_type AS ENUM (
    'VEG',
    'NON-VEG'
);


--
-- Name: enum_refunds_reason; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_refunds_reason AS ENUM (
    'PAYMENT_EXPIRED',
    'ORDER_CANCELLED',
    'DUPLICATE_PAYMENT',
    'CUSTOMER_COMPLAINT',
    'OTHER'
);


--
-- Name: enum_refunds_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_refunds_status AS ENUM (
    'PENDING',
    'PROCESSING',
    'PROCESSED',
    'FAILED'
);


--
-- Name: enum_sessions_revoked_reason; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_sessions_revoked_reason AS ENUM (
    'logout',
    'kicked_by_new_login',
    'force_reset_by_ops',
    'expired'
);


--
-- Name: enum_sessions_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_sessions_status AS ENUM (
    'active',
    'revoked'
);


--
-- Name: enum_users_dietary_pref; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_users_dietary_pref AS ENUM (
    'veg',
    'non_veg',
    'vegan',
    'no_pref'
);


--
-- Name: enum_users_fitness_goal; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_users_fitness_goal AS ENUM (
    'weight_loss',
    'muscle_gain',
    'maintenance',
    'general_health',
    'clean_eating',
    'high_protein'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: admin_users; Type: TABLE; Schema: admin; Owner: -
--

CREATE TABLE admin.admin_users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    email character varying(255) NOT NULL,
    password_hash character varying(255),
    full_name character varying(150) NOT NULL,
    phone character varying(20),
    status character varying(20) DEFAULT 'invited'::character varying NOT NULL,
    role_id uuid NOT NULL,
    last_login_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: roles; Type: TABLE; Schema: admin; Owner: -
--

CREATE TABLE admin.roles (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    key character varying(60) NOT NULL,
    name character varying(100) NOT NULL,
    is_system boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: CouponKitchens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."CouponKitchens" (
);


--
-- Name: Products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Products" (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    description text,
    category public."enum_Products_category" NOT NULL,
    image_url character varying(255),
    base_price numeric(10,2) NOT NULL,
    discount_price numeric(10,2),
    is_available boolean DEFAULT true,
    prep_time_min integer,
    serving_size character varying(255),
    spice_level integer DEFAULT 0,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: User; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."User" (
    id integer NOT NULL,
    email text NOT NULL,
    name text
);


--
-- Name: User_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."User_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: User_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."User_id_seq" OWNED BY public."User".id;


--
-- Name: _prisma_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public._prisma_migrations (
    id character varying(36) NOT NULL,
    checksum character varying(64) NOT NULL,
    finished_at timestamp with time zone,
    migration_name character varying(255) NOT NULL,
    logs text,
    rolled_back_at timestamp with time zone,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    applied_steps_count integer DEFAULT 0 NOT NULL
);


--
-- Name: addresses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.addresses (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    label public.enum_addresses_label DEFAULT 'HOME'::public.enum_addresses_label NOT NULL,
    custom_label character varying(50),
    line1 character varying(255) NOT NULL,
    line2 character varying(255),
    landmark character varying(255),
    city character varying(255) NOT NULL,
    state character varying(255) NOT NULL,
    pincode character varying(10) NOT NULL,
    country character varying(255) DEFAULT 'India'::character varying NOT NULL,
    latitude numeric(10,7),
    longitude numeric(10,7),
    is_default boolean DEFAULT false,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    receivers_name character varying(255),
    receivers_phone character varying(255),
    kitchen_id uuid
);


--
-- Name: admin_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admin_migrations (
    name character varying(255) NOT NULL
);


--
-- Name: cart_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cart_items (
    id uuid NOT NULL,
    cart_id uuid NOT NULL,
    product_id uuid NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: carts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.carts (
    id uuid NOT NULL,
    user_id uuid,
    session_id character varying(255),
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    applied_coupon_id uuid
);


--
-- Name: cash_deposits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cash_deposits (
    id uuid NOT NULL,
    driver_id uuid NOT NULL,
    kitchen_id uuid NOT NULL,
    amount numeric(12,2) NOT NULL,
    received_by uuid,
    note text,
    deposited_at timestamp with time zone NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: coupon_redemptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coupon_redemptions (
    id uuid NOT NULL,
    status public.enum_coupon_redemptions_status DEFAULT 'ACTIVE'::public.enum_coupon_redemptions_status,
    coupon_id uuid NOT NULL,
    user_id uuid NOT NULL,
    order_id uuid NOT NULL,
    discount_amount numeric(10,2) NOT NULL,
    redeemed_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: coupons; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coupons (
    id uuid NOT NULL,
    code character varying(255) NOT NULL,
    description character varying(255),
    scope public.enum_coupons_scope NOT NULL,
    user_id uuid,
    promoter_id uuid,
    discount_type public.enum_coupons_discount_type NOT NULL,
    discount_value numeric(10,2),
    max_discount_amount numeric(10,2),
    min_order_value numeric(10,2) DEFAULT 0,
    first_order_only boolean DEFAULT false,
    usage_limit_total integer,
    usage_limit_per_user integer DEFAULT 1,
    start_at timestamp with time zone,
    end_at timestamp with time zone,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    ishidden boolean DEFAULT false,
    title character varying(255)
);


--
-- Name: deliveries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.deliveries (
    id uuid NOT NULL,
    order_id uuid NOT NULL,
    order_number character varying(255) NOT NULL,
    kitchen_id uuid NOT NULL,
    driver_id uuid,
    status public.enum_deliveries_status DEFAULT 'AVAILABLE'::public.enum_deliveries_status NOT NULL,
    payment_mode public.enum_deliveries_payment_mode NOT NULL,
    cod_amount numeric(12,2) DEFAULT 0 NOT NULL,
    cod_collected_amount numeric(12,2),
    cod_collected_at timestamp with time zone,
    cash_deposit_id uuid,
    delivery_fee numeric(12,2) DEFAULT 0 NOT NULL,
    drop_lat numeric(10,7),
    drop_lng numeric(10,7),
    drop_address text,
    customer_name character varying(100),
    customer_mobile character varying(15),
    cancel_reason text,
    assigned_at timestamp with time zone,
    picked_up_at timestamp with time zone,
    delivered_at timestamp with time zone,
    version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: delivery_status_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.delivery_status_logs (
    id bigint NOT NULL,
    delivery_id uuid NOT NULL,
    from_status character varying(15),
    to_status character varying(15) NOT NULL,
    actor_type public.enum_delivery_status_logs_actor_type NOT NULL,
    actor_id uuid,
    lat numeric(10,7),
    lng numeric(10,7),
    note text,
    created_at timestamp with time zone NOT NULL
);


--
-- Name: delivery_status_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.delivery_status_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: delivery_status_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.delivery_status_logs_id_seq OWNED BY public.delivery_status_logs.id;


--
-- Name: driver_documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.driver_documents (
    id uuid NOT NULL,
    driver_id uuid NOT NULL,
    doc_type public.enum_driver_documents_doc_type NOT NULL,
    doc_number character varying(50),
    file_url text NOT NULL,
    expiry_date date,
    status public.enum_driver_documents_status DEFAULT 'PENDING'::public.enum_driver_documents_status NOT NULL,
    remarks text,
    verified_by uuid,
    verified_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: driver_kitchens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.driver_kitchens (
    id uuid NOT NULL,
    driver_id uuid NOT NULL,
    kitchen_id uuid NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: driver_otps; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.driver_otps (
    id uuid NOT NULL,
    mobile character varying(15) NOT NULL,
    otp_hash character varying(100) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    used_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL
);


--
-- Name: driver_review; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.driver_review (
    id uuid NOT NULL,
    delivery_id uuid NOT NULL,
    driver_id uuid NOT NULL,
    user_id uuid NOT NULL,
    rating smallint NOT NULL,
    review text,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: drivers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.drivers (
    id uuid NOT NULL,
    name character varying(100) NOT NULL,
    mobile character varying(15) NOT NULL,
    status public.enum_drivers_status DEFAULT 'PENDING'::public.enum_drivers_status NOT NULL,
    is_online boolean DEFAULT false NOT NULL,
    vehicle_type character varying(30),
    vehicle_number character varying(20),
    current_device_id character varying(100),
    fcm_token text,
    session_version integer DEFAULT 0 NOT NULL,
    last_lat numeric(10,7),
    last_lng numeric(10,7),
    last_seen_at timestamp with time zone,
    verified_by uuid,
    verified_at timestamp with time zone,
    created_by uuid,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    rating_sum integer DEFAULT 0 NOT NULL,
    rating_count integer DEFAULT 0 NOT NULL
);


--
-- Name: kitchen_inventory; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kitchen_inventory (
    id uuid NOT NULL,
    kitchen_id uuid NOT NULL,
    product_id uuid NOT NULL,
    quantity integer DEFAULT 0 NOT NULL,
    is_available boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: kitchen_users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kitchen_users (
    id uuid NOT NULL,
    kitchen_id uuid NOT NULL,
    password_hash character varying(255) NOT NULL,
    role public.enum_kitchen_users_role DEFAULT 'kitchen_default'::public.enum_kitchen_users_role NOT NULL,
    recovery_contact_phone character varying(255) NOT NULL,
    recovery_contact_email character varying(255),
    is_active boolean DEFAULT true NOT NULL,
    failed_login_count integer DEFAULT 0 NOT NULL,
    locked_until timestamp with time zone,
    last_login_at timestamp with time zone,
    password_changed_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: kitchens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kitchens (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    contact_phone character varying(255),
    line1 character varying(255) NOT NULL,
    line2 character varying(255),
    city character varying(255) NOT NULL,
    state character varying(255) NOT NULL,
    pincode character varying(10) NOT NULL,
    latitude numeric(10,7) NOT NULL,
    longitude numeric(10,7) NOT NULL,
    radius_km numeric(5,2) DEFAULT 12 NOT NULL,
    open_time time without time zone NOT NULL,
    close_time time without time zone NOT NULL,
    timezone character varying(255) DEFAULT 'Asia/Kolkata'::character varying NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    accepting_orders boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    kitchen_code character varying(255)
);


--
-- Name: COLUMN kitchens.radius_km; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.kitchens.radius_km IS 'Delivery radius in kilometers';


--
-- Name: COLUMN kitchens.open_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.kitchens.open_time IS 'Daily opening time e.g. 08:00:00';


--
-- Name: COLUMN kitchens.close_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.kitchens.close_time IS 'Daily closing time e.g. 22:00:00';


--
-- Name: COLUMN kitchens.timezone; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.kitchens.timezone IS 'IANA timezone for this kitchen';


--
-- Name: COLUMN kitchens.is_active; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.kitchens.is_active IS 'Kitchen exists and is operational';


--
-- Name: COLUMN kitchens.accepting_orders; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.kitchens.accepting_orders IS 'Admin can toggle off to pause orders';


--
-- Name: login_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.login_history (
    id uuid NOT NULL,
    kitchen_user_id uuid,
    attempted_kitchen_code character varying(255) NOT NULL,
    success boolean NOT NULL,
    failure_reason public.enum_login_history_failure_reason,
    device_id character varying(255),
    ip_address character varying(255) NOT NULL,
    location jsonb,
    session_id uuid,
    session_end_reason public.enum_login_history_session_end_reason,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_items (
    id uuid NOT NULL,
    order_id uuid NOT NULL,
    product_id uuid NOT NULL,
    product_name character varying(255) NOT NULL,
    product_image character varying(255),
    product_category character varying(255),
    quantity integer NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    total_price numeric(10,2) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    address_id uuid NOT NULL,
    order_number character varying(255) NOT NULL,
    status public.enum_orders_status DEFAULT 'PENDING'::public.enum_orders_status NOT NULL,
    subtotal numeric(10,2) NOT NULL,
    delivery_fee numeric(8,2) DEFAULT 0 NOT NULL,
    discount_amt numeric(8,2) DEFAULT 0 NOT NULL,
    tax_amt numeric(8,2) DEFAULT 0 NOT NULL,
    total_amt numeric(10,2) NOT NULL,
    coupon_code character varying(255),
    special_instr text,
    confirmed_at timestamp with time zone,
    preparing_at timestamp with time zone,
    out_for_delivery_at timestamp with time zone,
    delivered_at timestamp with time zone,
    cancelled_at timestamp with time zone,
    cancellation_reason character varying(255),
    cancelled_by public.enum_orders_cancelled_by,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    idempotency_key character varying(255),
    coupon_id uuid,
    coupon_discount_amount numeric(10,2) DEFAULT 0 NOT NULL,
    placed_at timestamp with time zone,
    kitchen_id uuid,
    prepared_at timestamp with time zone,
    payment_expires_at timestamp with time zone,
    payment_retry_lease_until timestamp with time zone
);


--
-- Name: otp_codes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.otp_codes (
    id uuid NOT NULL,
    phone character varying(255) NOT NULL,
    otp character varying(255) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    attempts integer DEFAULT 0,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    is_used boolean DEFAULT false,
    is_blocked boolean DEFAULT false
);


--
-- Name: payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payments (
    id uuid NOT NULL,
    order_id uuid NOT NULL,
    method public.enum_payments_method NOT NULL,
    status public.enum_payments_status DEFAULT 'PENDING'::public.enum_payments_status NOT NULL,
    amount numeric(10,2) NOT NULL,
    currency character varying(5) DEFAULT 'INR'::character varying NOT NULL,
    razorpay_order_id character varying(255),
    razorpay_payment_id character varying(255),
    razorpay_signature character varying(255),
    refund_id character varying(255),
    refund_amt numeric(10,2),
    refunded_at timestamp with time zone,
    paid_at timestamp with time zone,
    failed_at timestamp with time zone,
    failure_message character varying(255),
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: product_review; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_review (
    id uuid NOT NULL,
    order_item_id uuid NOT NULL,
    product_id uuid NOT NULL,
    user_id uuid NOT NULL,
    rating smallint NOT NULL,
    review text,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    description text,
    category public.enum_products_category NOT NULL,
    image_url character varying(255),
    base_price numeric(10,2) NOT NULL,
    discount_price numeric(10,2),
    is_available boolean DEFAULT true,
    prep_time_min integer,
    serving_size character varying(255),
    spice_level integer DEFAULT 0,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    deleted_at timestamp with time zone,
    type public.enum_products_type,
    calories_kcal integer,
    protein_g numeric(6,2),
    carbs_g numeric(6,2),
    fat_g numeric(6,2),
    fibre_g numeric(6,2),
    weight character varying(255),
    goal character varying(255),
    ingredients jsonb DEFAULT '[]'::jsonb,
    allergens jsonb DEFAULT '[]'::jsonb,
    is_featured boolean DEFAULT false,
    is_popular boolean DEFAULT false,
    total_orders integer DEFAULT 0,
    discontinued boolean DEFAULT false,
    rating_sum integer DEFAULT 0 NOT NULL,
    rating_count integer DEFAULT 0 NOT NULL
);


--
-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.refresh_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    token text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    ip_address character varying(255),
    user_agent character varying(255),
    is_revoked boolean DEFAULT false,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: refunds; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.refunds (
    id uuid NOT NULL,
    payment_id uuid NOT NULL,
    amount numeric(10,2) NOT NULL,
    status public.enum_refunds_status DEFAULT 'PENDING'::public.enum_refunds_status NOT NULL,
    reason public.enum_refunds_reason NOT NULL,
    remarks text,
    operation_key character varying(255) NOT NULL,
    razorpay_refund_id character varying(255),
    processed_at timestamp with time zone,
    failed_at timestamp with time zone,
    failure_message character varying(255),
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sessions (
    id uuid NOT NULL,
    kitchen_user_id uuid NOT NULL,
    device_id character varying(255),
    device_label character varying(255),
    ip_address character varying(255) NOT NULL,
    location jsonb,
    issued_at timestamp with time zone NOT NULL,
    last_active_at timestamp with time zone NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    refresh_token_hash character varying(255) NOT NULL,
    status public.enum_sessions_status DEFAULT 'active'::public.enum_sessions_status NOT NULL,
    revoked_at timestamp with time zone,
    revoked_reason public.enum_sessions_revoked_reason,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid NOT NULL,
    phone character varying(255),
    name character varying(255),
    email character varying(255),
    dietary_pref public.enum_users_dietary_pref,
    fitness_goal public.enum_users_fitness_goal,
    default_kitchen_id uuid,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    is_active boolean DEFAULT true,
    is_email_verified boolean DEFAULT false,
    dob date
);


--
-- Name: User id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."User" ALTER COLUMN id SET DEFAULT nextval('public."User_id_seq"'::regclass);


--
-- Name: delivery_status_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.delivery_status_logs ALTER COLUMN id SET DEFAULT nextval('public.delivery_status_logs_id_seq'::regclass);


--
-- Name: admin_users admin_users_pkey; Type: CONSTRAINT; Schema: admin; Owner: -
--

ALTER TABLE ONLY admin.admin_users
    ADD CONSTRAINT admin_users_pkey PRIMARY KEY (id);


--
-- Name: roles roles_key_key; Type: CONSTRAINT; Schema: admin; Owner: -
--

ALTER TABLE ONLY admin.roles
    ADD CONSTRAINT roles_key_key UNIQUE (key);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: admin; Owner: -
--

ALTER TABLE ONLY admin.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: Products Products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_pkey" PRIMARY KEY (id);


--
-- Name: Products Products_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key" UNIQUE (slug);


--
-- Name: Products Products_slug_key1; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key1" UNIQUE (slug);


--
-- Name: Products Products_slug_key10; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key10" UNIQUE (slug);


--
-- Name: Products Products_slug_key11; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key11" UNIQUE (slug);


--
-- Name: Products Products_slug_key12; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key12" UNIQUE (slug);


--
-- Name: Products Products_slug_key13; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key13" UNIQUE (slug);


--
-- Name: Products Products_slug_key14; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key14" UNIQUE (slug);


--
-- Name: Products Products_slug_key15; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key15" UNIQUE (slug);


--
-- Name: Products Products_slug_key16; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key16" UNIQUE (slug);


--
-- Name: Products Products_slug_key17; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key17" UNIQUE (slug);


--
-- Name: Products Products_slug_key2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key2" UNIQUE (slug);


--
-- Name: Products Products_slug_key3; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key3" UNIQUE (slug);


--
-- Name: Products Products_slug_key4; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key4" UNIQUE (slug);


--
-- Name: Products Products_slug_key5; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key5" UNIQUE (slug);


--
-- Name: Products Products_slug_key6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key6" UNIQUE (slug);


--
-- Name: Products Products_slug_key7; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key7" UNIQUE (slug);


--
-- Name: Products Products_slug_key8; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key8" UNIQUE (slug);


--
-- Name: Products Products_slug_key9; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Products"
    ADD CONSTRAINT "Products_slug_key9" UNIQUE (slug);


--
-- Name: User User_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."User"
    ADD CONSTRAINT "User_pkey" PRIMARY KEY (id);


--
-- Name: _prisma_migrations _prisma_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public._prisma_migrations
    ADD CONSTRAINT _prisma_migrations_pkey PRIMARY KEY (id);


--
-- Name: addresses addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT addresses_pkey PRIMARY KEY (id);


--
-- Name: admin_migrations admin_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_migrations
    ADD CONSTRAINT admin_migrations_pkey PRIMARY KEY (name);


--
-- Name: cart_items cart_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_pkey PRIMARY KEY (id);


--
-- Name: carts carts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_pkey PRIMARY KEY (id);


--
-- Name: cash_deposits cash_deposits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cash_deposits
    ADD CONSTRAINT cash_deposits_pkey PRIMARY KEY (id);


--
-- Name: coupon_redemptions coupon_redemptions_order_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupon_redemptions
    ADD CONSTRAINT coupon_redemptions_order_id_key UNIQUE (order_id);


--
-- Name: coupon_redemptions coupon_redemptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupon_redemptions
    ADD CONSTRAINT coupon_redemptions_pkey PRIMARY KEY (id);


--
-- Name: coupons coupons_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key UNIQUE (code);


--
-- Name: coupons coupons_code_key1; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key1 UNIQUE (code);


--
-- Name: coupons coupons_code_key10; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key10 UNIQUE (code);


--
-- Name: coupons coupons_code_key100; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key100 UNIQUE (code);


--
-- Name: coupons coupons_code_key101; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key101 UNIQUE (code);


--
-- Name: coupons coupons_code_key102; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key102 UNIQUE (code);


--
-- Name: coupons coupons_code_key103; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key103 UNIQUE (code);


--
-- Name: coupons coupons_code_key104; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key104 UNIQUE (code);


--
-- Name: coupons coupons_code_key105; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key105 UNIQUE (code);


--
-- Name: coupons coupons_code_key106; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key106 UNIQUE (code);


--
-- Name: coupons coupons_code_key107; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key107 UNIQUE (code);


--
-- Name: coupons coupons_code_key108; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key108 UNIQUE (code);


--
-- Name: coupons coupons_code_key109; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key109 UNIQUE (code);


--
-- Name: coupons coupons_code_key11; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key11 UNIQUE (code);


--
-- Name: coupons coupons_code_key110; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key110 UNIQUE (code);


--
-- Name: coupons coupons_code_key111; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key111 UNIQUE (code);


--
-- Name: coupons coupons_code_key112; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key112 UNIQUE (code);


--
-- Name: coupons coupons_code_key113; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key113 UNIQUE (code);


--
-- Name: coupons coupons_code_key114; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key114 UNIQUE (code);


--
-- Name: coupons coupons_code_key115; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key115 UNIQUE (code);


--
-- Name: coupons coupons_code_key116; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key116 UNIQUE (code);


--
-- Name: coupons coupons_code_key117; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key117 UNIQUE (code);


--
-- Name: coupons coupons_code_key118; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key118 UNIQUE (code);


--
-- Name: coupons coupons_code_key119; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key119 UNIQUE (code);


--
-- Name: coupons coupons_code_key12; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key12 UNIQUE (code);


--
-- Name: coupons coupons_code_key120; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key120 UNIQUE (code);


--
-- Name: coupons coupons_code_key121; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key121 UNIQUE (code);


--
-- Name: coupons coupons_code_key122; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key122 UNIQUE (code);


--
-- Name: coupons coupons_code_key123; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key123 UNIQUE (code);


--
-- Name: coupons coupons_code_key124; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key124 UNIQUE (code);


--
-- Name: coupons coupons_code_key125; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key125 UNIQUE (code);


--
-- Name: coupons coupons_code_key126; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key126 UNIQUE (code);


--
-- Name: coupons coupons_code_key127; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key127 UNIQUE (code);


--
-- Name: coupons coupons_code_key128; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key128 UNIQUE (code);


--
-- Name: coupons coupons_code_key129; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key129 UNIQUE (code);


--
-- Name: coupons coupons_code_key13; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key13 UNIQUE (code);


--
-- Name: coupons coupons_code_key130; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key130 UNIQUE (code);


--
-- Name: coupons coupons_code_key131; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key131 UNIQUE (code);


--
-- Name: coupons coupons_code_key132; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key132 UNIQUE (code);


--
-- Name: coupons coupons_code_key133; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key133 UNIQUE (code);


--
-- Name: coupons coupons_code_key134; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key134 UNIQUE (code);


--
-- Name: coupons coupons_code_key135; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key135 UNIQUE (code);


--
-- Name: coupons coupons_code_key136; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key136 UNIQUE (code);


--
-- Name: coupons coupons_code_key137; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key137 UNIQUE (code);


--
-- Name: coupons coupons_code_key138; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key138 UNIQUE (code);


--
-- Name: coupons coupons_code_key139; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key139 UNIQUE (code);


--
-- Name: coupons coupons_code_key14; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key14 UNIQUE (code);


--
-- Name: coupons coupons_code_key140; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key140 UNIQUE (code);


--
-- Name: coupons coupons_code_key141; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key141 UNIQUE (code);


--
-- Name: coupons coupons_code_key142; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key142 UNIQUE (code);


--
-- Name: coupons coupons_code_key143; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key143 UNIQUE (code);


--
-- Name: coupons coupons_code_key144; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key144 UNIQUE (code);


--
-- Name: coupons coupons_code_key145; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key145 UNIQUE (code);


--
-- Name: coupons coupons_code_key146; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key146 UNIQUE (code);


--
-- Name: coupons coupons_code_key147; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key147 UNIQUE (code);


--
-- Name: coupons coupons_code_key148; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key148 UNIQUE (code);


--
-- Name: coupons coupons_code_key149; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key149 UNIQUE (code);


--
-- Name: coupons coupons_code_key15; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key15 UNIQUE (code);


--
-- Name: coupons coupons_code_key150; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key150 UNIQUE (code);


--
-- Name: coupons coupons_code_key151; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key151 UNIQUE (code);


--
-- Name: coupons coupons_code_key152; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key152 UNIQUE (code);


--
-- Name: coupons coupons_code_key153; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key153 UNIQUE (code);


--
-- Name: coupons coupons_code_key154; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key154 UNIQUE (code);


--
-- Name: coupons coupons_code_key155; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key155 UNIQUE (code);


--
-- Name: coupons coupons_code_key156; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key156 UNIQUE (code);


--
-- Name: coupons coupons_code_key157; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key157 UNIQUE (code);


--
-- Name: coupons coupons_code_key158; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key158 UNIQUE (code);


--
-- Name: coupons coupons_code_key159; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key159 UNIQUE (code);


--
-- Name: coupons coupons_code_key16; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key16 UNIQUE (code);


--
-- Name: coupons coupons_code_key160; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key160 UNIQUE (code);


--
-- Name: coupons coupons_code_key161; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key161 UNIQUE (code);


--
-- Name: coupons coupons_code_key162; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key162 UNIQUE (code);


--
-- Name: coupons coupons_code_key163; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key163 UNIQUE (code);


--
-- Name: coupons coupons_code_key164; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key164 UNIQUE (code);


--
-- Name: coupons coupons_code_key165; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key165 UNIQUE (code);


--
-- Name: coupons coupons_code_key166; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key166 UNIQUE (code);


--
-- Name: coupons coupons_code_key167; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key167 UNIQUE (code);


--
-- Name: coupons coupons_code_key168; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key168 UNIQUE (code);


--
-- Name: coupons coupons_code_key169; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key169 UNIQUE (code);


--
-- Name: coupons coupons_code_key17; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key17 UNIQUE (code);


--
-- Name: coupons coupons_code_key170; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key170 UNIQUE (code);


--
-- Name: coupons coupons_code_key171; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key171 UNIQUE (code);


--
-- Name: coupons coupons_code_key172; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key172 UNIQUE (code);


--
-- Name: coupons coupons_code_key173; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key173 UNIQUE (code);


--
-- Name: coupons coupons_code_key174; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key174 UNIQUE (code);


--
-- Name: coupons coupons_code_key175; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key175 UNIQUE (code);


--
-- Name: coupons coupons_code_key176; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key176 UNIQUE (code);


--
-- Name: coupons coupons_code_key177; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key177 UNIQUE (code);


--
-- Name: coupons coupons_code_key178; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key178 UNIQUE (code);


--
-- Name: coupons coupons_code_key179; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key179 UNIQUE (code);


--
-- Name: coupons coupons_code_key18; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key18 UNIQUE (code);


--
-- Name: coupons coupons_code_key180; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key180 UNIQUE (code);


--
-- Name: coupons coupons_code_key181; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key181 UNIQUE (code);


--
-- Name: coupons coupons_code_key182; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key182 UNIQUE (code);


--
-- Name: coupons coupons_code_key183; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key183 UNIQUE (code);


--
-- Name: coupons coupons_code_key184; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key184 UNIQUE (code);


--
-- Name: coupons coupons_code_key185; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key185 UNIQUE (code);


--
-- Name: coupons coupons_code_key186; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key186 UNIQUE (code);


--
-- Name: coupons coupons_code_key187; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key187 UNIQUE (code);


--
-- Name: coupons coupons_code_key188; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key188 UNIQUE (code);


--
-- Name: coupons coupons_code_key189; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key189 UNIQUE (code);


--
-- Name: coupons coupons_code_key19; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key19 UNIQUE (code);


--
-- Name: coupons coupons_code_key190; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key190 UNIQUE (code);


--
-- Name: coupons coupons_code_key191; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key191 UNIQUE (code);


--
-- Name: coupons coupons_code_key192; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key192 UNIQUE (code);


--
-- Name: coupons coupons_code_key193; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key193 UNIQUE (code);


--
-- Name: coupons coupons_code_key194; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key194 UNIQUE (code);


--
-- Name: coupons coupons_code_key195; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key195 UNIQUE (code);


--
-- Name: coupons coupons_code_key196; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key196 UNIQUE (code);


--
-- Name: coupons coupons_code_key197; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key197 UNIQUE (code);


--
-- Name: coupons coupons_code_key198; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key198 UNIQUE (code);


--
-- Name: coupons coupons_code_key199; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key199 UNIQUE (code);


--
-- Name: coupons coupons_code_key2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key2 UNIQUE (code);


--
-- Name: coupons coupons_code_key20; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key20 UNIQUE (code);


--
-- Name: coupons coupons_code_key200; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key200 UNIQUE (code);


--
-- Name: coupons coupons_code_key201; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key201 UNIQUE (code);


--
-- Name: coupons coupons_code_key202; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key202 UNIQUE (code);


--
-- Name: coupons coupons_code_key203; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key203 UNIQUE (code);


--
-- Name: coupons coupons_code_key204; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key204 UNIQUE (code);


--
-- Name: coupons coupons_code_key205; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key205 UNIQUE (code);


--
-- Name: coupons coupons_code_key206; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key206 UNIQUE (code);


--
-- Name: coupons coupons_code_key207; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key207 UNIQUE (code);


--
-- Name: coupons coupons_code_key208; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key208 UNIQUE (code);


--
-- Name: coupons coupons_code_key209; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key209 UNIQUE (code);


--
-- Name: coupons coupons_code_key21; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key21 UNIQUE (code);


--
-- Name: coupons coupons_code_key210; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key210 UNIQUE (code);


--
-- Name: coupons coupons_code_key211; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key211 UNIQUE (code);


--
-- Name: coupons coupons_code_key212; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key212 UNIQUE (code);


--
-- Name: coupons coupons_code_key213; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key213 UNIQUE (code);


--
-- Name: coupons coupons_code_key214; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key214 UNIQUE (code);


--
-- Name: coupons coupons_code_key215; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key215 UNIQUE (code);


--
-- Name: coupons coupons_code_key216; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key216 UNIQUE (code);


--
-- Name: coupons coupons_code_key217; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key217 UNIQUE (code);


--
-- Name: coupons coupons_code_key218; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key218 UNIQUE (code);


--
-- Name: coupons coupons_code_key219; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key219 UNIQUE (code);


--
-- Name: coupons coupons_code_key22; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key22 UNIQUE (code);


--
-- Name: coupons coupons_code_key220; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key220 UNIQUE (code);


--
-- Name: coupons coupons_code_key221; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key221 UNIQUE (code);


--
-- Name: coupons coupons_code_key222; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key222 UNIQUE (code);


--
-- Name: coupons coupons_code_key223; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key223 UNIQUE (code);


--
-- Name: coupons coupons_code_key224; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key224 UNIQUE (code);


--
-- Name: coupons coupons_code_key23; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key23 UNIQUE (code);


--
-- Name: coupons coupons_code_key24; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key24 UNIQUE (code);


--
-- Name: coupons coupons_code_key25; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key25 UNIQUE (code);


--
-- Name: coupons coupons_code_key26; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key26 UNIQUE (code);


--
-- Name: coupons coupons_code_key27; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key27 UNIQUE (code);


--
-- Name: coupons coupons_code_key28; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key28 UNIQUE (code);


--
-- Name: coupons coupons_code_key29; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key29 UNIQUE (code);


--
-- Name: coupons coupons_code_key3; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key3 UNIQUE (code);


--
-- Name: coupons coupons_code_key30; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key30 UNIQUE (code);


--
-- Name: coupons coupons_code_key31; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key31 UNIQUE (code);


--
-- Name: coupons coupons_code_key32; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key32 UNIQUE (code);


--
-- Name: coupons coupons_code_key33; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key33 UNIQUE (code);


--
-- Name: coupons coupons_code_key34; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key34 UNIQUE (code);


--
-- Name: coupons coupons_code_key35; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key35 UNIQUE (code);


--
-- Name: coupons coupons_code_key36; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key36 UNIQUE (code);


--
-- Name: coupons coupons_code_key37; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key37 UNIQUE (code);


--
-- Name: coupons coupons_code_key38; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key38 UNIQUE (code);


--
-- Name: coupons coupons_code_key39; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key39 UNIQUE (code);


--
-- Name: coupons coupons_code_key4; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key4 UNIQUE (code);


--
-- Name: coupons coupons_code_key40; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key40 UNIQUE (code);


--
-- Name: coupons coupons_code_key41; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key41 UNIQUE (code);


--
-- Name: coupons coupons_code_key42; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key42 UNIQUE (code);


--
-- Name: coupons coupons_code_key43; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key43 UNIQUE (code);


--
-- Name: coupons coupons_code_key44; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key44 UNIQUE (code);


--
-- Name: coupons coupons_code_key45; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key45 UNIQUE (code);


--
-- Name: coupons coupons_code_key46; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key46 UNIQUE (code);


--
-- Name: coupons coupons_code_key47; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key47 UNIQUE (code);


--
-- Name: coupons coupons_code_key48; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key48 UNIQUE (code);


--
-- Name: coupons coupons_code_key49; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key49 UNIQUE (code);


--
-- Name: coupons coupons_code_key5; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key5 UNIQUE (code);


--
-- Name: coupons coupons_code_key50; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key50 UNIQUE (code);


--
-- Name: coupons coupons_code_key51; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key51 UNIQUE (code);


--
-- Name: coupons coupons_code_key52; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key52 UNIQUE (code);


--
-- Name: coupons coupons_code_key53; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key53 UNIQUE (code);


--
-- Name: coupons coupons_code_key54; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key54 UNIQUE (code);


--
-- Name: coupons coupons_code_key55; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key55 UNIQUE (code);


--
-- Name: coupons coupons_code_key56; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key56 UNIQUE (code);


--
-- Name: coupons coupons_code_key57; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key57 UNIQUE (code);


--
-- Name: coupons coupons_code_key58; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key58 UNIQUE (code);


--
-- Name: coupons coupons_code_key59; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key59 UNIQUE (code);


--
-- Name: coupons coupons_code_key6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key6 UNIQUE (code);


--
-- Name: coupons coupons_code_key60; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key60 UNIQUE (code);


--
-- Name: coupons coupons_code_key61; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key61 UNIQUE (code);


--
-- Name: coupons coupons_code_key62; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key62 UNIQUE (code);


--
-- Name: coupons coupons_code_key63; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key63 UNIQUE (code);


--
-- Name: coupons coupons_code_key64; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key64 UNIQUE (code);


--
-- Name: coupons coupons_code_key65; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key65 UNIQUE (code);


--
-- Name: coupons coupons_code_key66; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key66 UNIQUE (code);


--
-- Name: coupons coupons_code_key67; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key67 UNIQUE (code);


--
-- Name: coupons coupons_code_key68; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key68 UNIQUE (code);


--
-- Name: coupons coupons_code_key69; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key69 UNIQUE (code);


--
-- Name: coupons coupons_code_key7; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key7 UNIQUE (code);


--
-- Name: coupons coupons_code_key70; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key70 UNIQUE (code);


--
-- Name: coupons coupons_code_key71; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key71 UNIQUE (code);


--
-- Name: coupons coupons_code_key72; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key72 UNIQUE (code);


--
-- Name: coupons coupons_code_key73; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key73 UNIQUE (code);


--
-- Name: coupons coupons_code_key74; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key74 UNIQUE (code);


--
-- Name: coupons coupons_code_key75; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key75 UNIQUE (code);


--
-- Name: coupons coupons_code_key76; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key76 UNIQUE (code);


--
-- Name: coupons coupons_code_key77; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key77 UNIQUE (code);


--
-- Name: coupons coupons_code_key78; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key78 UNIQUE (code);


--
-- Name: coupons coupons_code_key79; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key79 UNIQUE (code);


--
-- Name: coupons coupons_code_key8; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key8 UNIQUE (code);


--
-- Name: coupons coupons_code_key80; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key80 UNIQUE (code);


--
-- Name: coupons coupons_code_key81; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key81 UNIQUE (code);


--
-- Name: coupons coupons_code_key82; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key82 UNIQUE (code);


--
-- Name: coupons coupons_code_key83; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key83 UNIQUE (code);


--
-- Name: coupons coupons_code_key84; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key84 UNIQUE (code);


--
-- Name: coupons coupons_code_key85; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key85 UNIQUE (code);


--
-- Name: coupons coupons_code_key86; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key86 UNIQUE (code);


--
-- Name: coupons coupons_code_key87; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key87 UNIQUE (code);


--
-- Name: coupons coupons_code_key88; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key88 UNIQUE (code);


--
-- Name: coupons coupons_code_key89; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key89 UNIQUE (code);


--
-- Name: coupons coupons_code_key9; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key9 UNIQUE (code);


--
-- Name: coupons coupons_code_key90; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key90 UNIQUE (code);


--
-- Name: coupons coupons_code_key91; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key91 UNIQUE (code);


--
-- Name: coupons coupons_code_key92; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key92 UNIQUE (code);


--
-- Name: coupons coupons_code_key93; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key93 UNIQUE (code);


--
-- Name: coupons coupons_code_key94; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key94 UNIQUE (code);


--
-- Name: coupons coupons_code_key95; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key95 UNIQUE (code);


--
-- Name: coupons coupons_code_key96; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key96 UNIQUE (code);


--
-- Name: coupons coupons_code_key97; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key97 UNIQUE (code);


--
-- Name: coupons coupons_code_key98; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key98 UNIQUE (code);


--
-- Name: coupons coupons_code_key99; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_code_key99 UNIQUE (code);


--
-- Name: coupons coupons_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_pkey PRIMARY KEY (id);


--
-- Name: deliveries deliveries_order_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deliveries
    ADD CONSTRAINT deliveries_order_id_key UNIQUE (order_id);


--
-- Name: deliveries deliveries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deliveries
    ADD CONSTRAINT deliveries_pkey PRIMARY KEY (id);


--
-- Name: delivery_status_logs delivery_status_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.delivery_status_logs
    ADD CONSTRAINT delivery_status_logs_pkey PRIMARY KEY (id);


--
-- Name: driver_documents driver_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_documents
    ADD CONSTRAINT driver_documents_pkey PRIMARY KEY (id);


--
-- Name: driver_kitchens driver_kitchens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_kitchens
    ADD CONSTRAINT driver_kitchens_pkey PRIMARY KEY (id);


--
-- Name: driver_otps driver_otps_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_otps
    ADD CONSTRAINT driver_otps_pkey PRIMARY KEY (id);


--
-- Name: driver_review driver_review_delivery_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_review
    ADD CONSTRAINT driver_review_delivery_id_key UNIQUE (delivery_id);


--
-- Name: driver_review driver_review_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_review
    ADD CONSTRAINT driver_review_pkey PRIMARY KEY (id);


--
-- Name: drivers drivers_mobile_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key1; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key1 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key10; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key10 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key11; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key11 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key12; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key12 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key13; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key13 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key14; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key14 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key15; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key15 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key16; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key16 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key17; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key17 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key18; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key18 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key19; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key19 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key2 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key20; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key20 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key21; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key21 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key22; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key22 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key23; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key23 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key24; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key24 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key25; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key25 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key26; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key26 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key27; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key27 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key28; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key28 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key29; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key29 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key3; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key3 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key30; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key30 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key31; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key31 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key32; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key32 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key33; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key33 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key34; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key34 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key35; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key35 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key36; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key36 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key37; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key37 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key38; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key38 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key39; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key39 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key4; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key4 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key40; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key40 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key41; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key41 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key42; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key42 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key43; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key43 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key44; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key44 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key45; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key45 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key46; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key46 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key47; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key47 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key48; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key48 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key49; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key49 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key5; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key5 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key50; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key50 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key51; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key51 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key52; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key52 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key53; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key53 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key54; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key54 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key55; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key55 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key56; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key56 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key57; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key57 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key58; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key58 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key59; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key59 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key6 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key60; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key60 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key7; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key7 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key8; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key8 UNIQUE (mobile);


--
-- Name: drivers drivers_mobile_key9; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_mobile_key9 UNIQUE (mobile);


--
-- Name: drivers drivers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_pkey PRIMARY KEY (id);


--
-- Name: kitchen_inventory kitchen_inventory_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchen_inventory
    ADD CONSTRAINT kitchen_inventory_pkey PRIMARY KEY (id);


--
-- Name: kitchen_users kitchen_users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchen_users
    ADD CONSTRAINT kitchen_users_pkey PRIMARY KEY (id);


--
-- Name: kitchens kitchens_kitchen_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key1; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key1 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key10; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key10 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key100; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key100 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key101; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key101 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key102; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key102 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key103; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key103 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key104; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key104 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key105; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key105 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key106; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key106 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key107; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key107 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key108; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key108 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key109; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key109 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key11; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key11 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key110; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key110 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key111; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key111 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key112; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key112 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key113; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key113 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key114; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key114 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key115; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key115 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key116; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key116 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key117; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key117 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key118; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key118 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key119; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key119 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key12; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key12 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key120; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key120 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key121; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key121 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key122; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key122 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key123; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key123 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key124; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key124 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key125; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key125 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key126; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key126 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key127; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key127 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key13; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key13 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key14; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key14 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key15; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key15 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key16; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key16 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key17; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key17 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key18; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key18 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key19; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key19 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key2 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key20; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key20 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key21; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key21 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key22; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key22 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key23; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key23 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key24; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key24 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key25; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key25 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key26; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key26 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key27; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key27 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key28; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key28 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key29; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key29 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key3; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key3 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key30; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key30 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key31; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key31 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key32; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key32 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key33; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key33 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key34; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key34 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key35; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key35 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key36; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key36 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key37; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key37 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key38; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key38 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key39; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key39 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key4; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key4 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key40; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key40 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key41; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key41 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key42; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key42 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key43; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key43 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key44; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key44 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key45; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key45 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key46; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key46 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key47; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key47 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key48; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key48 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key49; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key49 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key5; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key5 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key50; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key50 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key51; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key51 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key52; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key52 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key53; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key53 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key54; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key54 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key55; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key55 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key56; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key56 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key57; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key57 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key58; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key58 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key59; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key59 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key6 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key60; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key60 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key61; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key61 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key62; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key62 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key63; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key63 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key64; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key64 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key65; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key65 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key66; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key66 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key67; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key67 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key68; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key68 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key69; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key69 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key7; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key7 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key70; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key70 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key71; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key71 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key72; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key72 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key73; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key73 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key74; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key74 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key75; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key75 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key76; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key76 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key77; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key77 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key78; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key78 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key79; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key79 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key8; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key8 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key80; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key80 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key81; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key81 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key82; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key82 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key83; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key83 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key84; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key84 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key85; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key85 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key86; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key86 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key87; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key87 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key88; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key88 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key89; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key89 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key9; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key9 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key90; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key90 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key91; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key91 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key92; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key92 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key93; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key93 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key94; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key94 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key95; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key95 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key96; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key96 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key97; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key97 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key98; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key98 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_kitchen_code_key99; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_kitchen_code_key99 UNIQUE (kitchen_code);


--
-- Name: kitchens kitchens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchens
    ADD CONSTRAINT kitchens_pkey PRIMARY KEY (id);


--
-- Name: login_history login_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login_history
    ADD CONSTRAINT login_history_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: orders orders_idempotency_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key1; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key1 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key10; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key10 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key100; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key100 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key101; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key101 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key102; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key102 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key103; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key103 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key104; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key104 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key105; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key105 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key106; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key106 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key107; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key107 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key108; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key108 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key109; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key109 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key11; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key11 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key110; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key110 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key111; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key111 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key112; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key112 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key113; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key113 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key114; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key114 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key115; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key115 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key116; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key116 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key117; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key117 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key118; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key118 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key119; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key119 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key12; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key12 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key120; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key120 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key121; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key121 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key122; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key122 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key123; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key123 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key124; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key124 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key125; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key125 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key126; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key126 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key127; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key127 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key128; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key128 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key129; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key129 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key13; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key13 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key130; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key130 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key131; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key131 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key132; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key132 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key133; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key133 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key134; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key134 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key135; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key135 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key136; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key136 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key137; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key137 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key138; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key138 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key139; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key139 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key14; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key14 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key140; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key140 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key141; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key141 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key142; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key142 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key143; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key143 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key144; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key144 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key145; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key145 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key146; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key146 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key147; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key147 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key148; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key148 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key149; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key149 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key15; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key15 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key150; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key150 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key151; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key151 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key152; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key152 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key153; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key153 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key154; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key154 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key155; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key155 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key156; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key156 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key157; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key157 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key158; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key158 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key159; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key159 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key16; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key16 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key160; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key160 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key161; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key161 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key162; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key162 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key163; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key163 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key164; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key164 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key165; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key165 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key166; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key166 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key167; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key167 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key168; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key168 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key169; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key169 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key17; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key17 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key170; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key170 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key171; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key171 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key172; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key172 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key173; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key173 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key174; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key174 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key175; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key175 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key176; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key176 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key177; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key177 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key178; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key178 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key179; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key179 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key18; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key18 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key180; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key180 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key181; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key181 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key182; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key182 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key183; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key183 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key184; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key184 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key185; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key185 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key186; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key186 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key187; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key187 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key188; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key188 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key189; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key189 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key19; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key19 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key190; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key190 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key191; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key191 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key192; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key192 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key193; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key193 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key194; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key194 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key195; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key195 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key196; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key196 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key197; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key197 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key198; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key198 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key199; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key199 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key2 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key20; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key20 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key200; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key200 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key201; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key201 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key202; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key202 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key203; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key203 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key204; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key204 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key205; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key205 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key206; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key206 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key207; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key207 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key208; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key208 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key209; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key209 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key21; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key21 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key210; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key210 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key211; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key211 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key212; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key212 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key213; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key213 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key214; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key214 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key215; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key215 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key216; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key216 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key217; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key217 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key218; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key218 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key219; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key219 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key22; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key22 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key220; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key220 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key221; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key221 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key222; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key222 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key223; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key223 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key224; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key224 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key225; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key225 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key226; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key226 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key227; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key227 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key228; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key228 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key229; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key229 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key23; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key23 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key230; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key230 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key231; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key231 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key232; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key232 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key233; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key233 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key234; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key234 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key235; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key235 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key236; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key236 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key237; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key237 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key238; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key238 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key239; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key239 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key24; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key24 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key240; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key240 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key241; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key241 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key242; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key242 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key243; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key243 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key244; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key244 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key245; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key245 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key246; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key246 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key247; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key247 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key248; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key248 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key249; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key249 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key25; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key25 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key250; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key250 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key251; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key251 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key26; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key26 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key27; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key27 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key28; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key28 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key29; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key29 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key3; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key3 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key30; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key30 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key31; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key31 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key32; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key32 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key33; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key33 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key34; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key34 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key35; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key35 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key36; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key36 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key37; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key37 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key38; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key38 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key39; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key39 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key4; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key4 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key40; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key40 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key41; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key41 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key42; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key42 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key43; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key43 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key44; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key44 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key45; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key45 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key46; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key46 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key47; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key47 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key48; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key48 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key49; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key49 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key5; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key5 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key50; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key50 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key51; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key51 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key52; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key52 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key53; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key53 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key54; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key54 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key55; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key55 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key56; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key56 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key57; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key57 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key58; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key58 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key59; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key59 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key6 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key60; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key60 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key61; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key61 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key62; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key62 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key63; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key63 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key64; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key64 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key65; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key65 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key66; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key66 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key67; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key67 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key68; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key68 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key69; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key69 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key7; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key7 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key70; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key70 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key71; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key71 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key72; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key72 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key73; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key73 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key74; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key74 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key75; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key75 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key76; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key76 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key77; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key77 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key78; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key78 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key79; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key79 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key8; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key8 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key80; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key80 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key81; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key81 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key82; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key82 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key83; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key83 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key84; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key84 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key85; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key85 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key86; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key86 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key87; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key87 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key88; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key88 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key89; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key89 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key9; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key9 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key90; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key90 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key91; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key91 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key92; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key92 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key93; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key93 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key94; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key94 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key95; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key95 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key96; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key96 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key97; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key97 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key98; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key98 UNIQUE (idempotency_key);


--
-- Name: orders orders_idempotency_key_key99; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_idempotency_key_key99 UNIQUE (idempotency_key);


--
-- Name: orders orders_order_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key UNIQUE (order_number);


--
-- Name: orders orders_order_number_key1; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key1 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key10; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key10 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key100; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key100 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key101; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key101 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key102; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key102 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key103; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key103 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key104; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key104 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key105; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key105 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key106; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key106 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key107; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key107 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key108; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key108 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key109; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key109 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key11; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key11 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key110; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key110 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key111; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key111 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key112; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key112 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key113; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key113 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key114; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key114 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key115; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key115 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key116; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key116 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key117; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key117 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key118; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key118 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key119; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key119 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key12; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key12 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key120; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key120 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key121; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key121 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key122; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key122 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key123; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key123 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key124; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key124 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key125; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key125 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key126; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key126 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key127; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key127 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key128; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key128 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key129; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key129 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key13; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key13 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key130; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key130 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key131; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key131 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key132; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key132 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key133; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key133 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key134; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key134 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key135; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key135 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key136; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key136 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key137; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key137 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key138; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key138 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key139; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key139 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key14; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key14 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key140; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key140 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key141; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key141 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key142; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key142 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key143; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key143 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key144; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key144 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key145; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key145 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key146; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key146 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key147; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key147 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key148; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key148 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key149; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key149 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key15; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key15 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key150; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key150 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key151; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key151 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key152; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key152 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key153; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key153 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key154; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key154 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key155; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key155 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key156; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key156 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key157; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key157 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key158; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key158 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key159; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key159 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key16; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key16 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key160; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key160 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key161; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key161 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key162; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key162 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key163; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key163 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key164; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key164 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key165; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key165 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key166; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key166 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key167; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key167 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key168; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key168 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key169; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key169 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key17; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key17 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key170; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key170 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key171; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key171 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key172; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key172 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key173; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key173 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key174; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key174 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key175; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key175 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key176; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key176 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key177; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key177 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key178; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key178 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key179; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key179 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key18; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key18 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key180; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key180 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key181; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key181 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key182; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key182 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key183; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key183 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key184; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key184 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key185; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key185 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key186; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key186 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key187; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key187 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key188; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key188 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key189; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key189 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key19; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key19 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key190; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key190 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key191; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key191 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key192; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key192 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key193; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key193 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key194; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key194 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key195; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key195 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key196; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key196 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key197; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key197 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key198; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key198 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key199; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key199 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key2 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key20; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key20 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key200; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key200 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key201; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key201 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key202; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key202 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key203; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key203 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key204; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key204 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key205; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key205 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key206; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key206 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key207; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key207 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key208; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key208 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key209; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key209 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key21; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key21 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key210; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key210 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key211; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key211 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key212; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key212 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key213; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key213 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key214; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key214 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key215; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key215 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key216; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key216 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key217; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key217 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key218; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key218 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key219; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key219 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key22; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key22 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key220; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key220 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key221; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key221 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key222; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key222 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key223; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key223 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key224; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key224 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key225; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key225 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key226; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key226 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key227; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key227 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key228; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key228 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key229; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key229 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key23; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key23 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key230; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key230 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key231; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key231 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key232; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key232 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key233; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key233 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key234; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key234 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key235; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key235 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key236; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key236 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key237; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key237 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key238; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key238 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key239; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key239 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key24; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key24 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key240; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key240 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key241; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key241 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key242; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key242 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key243; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key243 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key244; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key244 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key245; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key245 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key246; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key246 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key247; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key247 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key248; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key248 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key249; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key249 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key25; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key25 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key250; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key250 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key251; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key251 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key252; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key252 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key253; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key253 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key254; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key254 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key255; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key255 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key26; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key26 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key27; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key27 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key28; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key28 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key29; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key29 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key3; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key3 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key30; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key30 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key31; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key31 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key32; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key32 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key33; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key33 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key34; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key34 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key35; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key35 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key36; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key36 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key37; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key37 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key38; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key38 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key39; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key39 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key4; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key4 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key40; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key40 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key41; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key41 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key42; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key42 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key43; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key43 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key44; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key44 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key45; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key45 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key46; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key46 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key47; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key47 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key48; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key48 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key49; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key49 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key5; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key5 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key50; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key50 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key51; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key51 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key52; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key52 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key53; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key53 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key54; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key54 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key55; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key55 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key56; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key56 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key57; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key57 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key58; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key58 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key59; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key59 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key6 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key60; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key60 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key61; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key61 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key62; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key62 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key63; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key63 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key64; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key64 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key65; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key65 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key66; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key66 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key67; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key67 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key68; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key68 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key69; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key69 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key7; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key7 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key70; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key70 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key71; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key71 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key72; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key72 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key73; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key73 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key74; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key74 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key75; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key75 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key76; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key76 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key77; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key77 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key78; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key78 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key79; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key79 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key8; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key8 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key80; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key80 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key81; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key81 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key82; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key82 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key83; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key83 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key84; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key84 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key85; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key85 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key86; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key86 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key87; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key87 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key88; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key88 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key89; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key89 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key9; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key9 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key90; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key90 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key91; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key91 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key92; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key92 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key93; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key93 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key94; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key94 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key95; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key95 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key96; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key96 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key97; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key97 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key98; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key98 UNIQUE (order_number);


--
-- Name: orders orders_order_number_key99; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key99 UNIQUE (order_number);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: otp_codes otp_codes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.otp_codes
    ADD CONSTRAINT otp_codes_pkey PRIMARY KEY (id);


--
-- Name: payments payments_order_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_order_id_key UNIQUE (order_id);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- Name: product_review product_review_order_item_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_review
    ADD CONSTRAINT product_review_order_item_id_key UNIQUE (order_item_id);


--
-- Name: product_review product_review_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_review
    ADD CONSTRAINT product_review_pkey PRIMARY KEY (id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: products products_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key UNIQUE (slug);


--
-- Name: products products_slug_key1; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key1 UNIQUE (slug);


--
-- Name: products products_slug_key10; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key10 UNIQUE (slug);


--
-- Name: products products_slug_key100; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key100 UNIQUE (slug);


--
-- Name: products products_slug_key101; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key101 UNIQUE (slug);


--
-- Name: products products_slug_key102; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key102 UNIQUE (slug);


--
-- Name: products products_slug_key103; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key103 UNIQUE (slug);


--
-- Name: products products_slug_key104; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key104 UNIQUE (slug);


--
-- Name: products products_slug_key105; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key105 UNIQUE (slug);


--
-- Name: products products_slug_key106; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key106 UNIQUE (slug);


--
-- Name: products products_slug_key107; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key107 UNIQUE (slug);


--
-- Name: products products_slug_key108; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key108 UNIQUE (slug);


--
-- Name: products products_slug_key109; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key109 UNIQUE (slug);


--
-- Name: products products_slug_key11; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key11 UNIQUE (slug);


--
-- Name: products products_slug_key110; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key110 UNIQUE (slug);


--
-- Name: products products_slug_key111; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key111 UNIQUE (slug);


--
-- Name: products products_slug_key112; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key112 UNIQUE (slug);


--
-- Name: products products_slug_key113; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key113 UNIQUE (slug);


--
-- Name: products products_slug_key114; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key114 UNIQUE (slug);


--
-- Name: products products_slug_key115; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key115 UNIQUE (slug);


--
-- Name: products products_slug_key116; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key116 UNIQUE (slug);


--
-- Name: products products_slug_key117; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key117 UNIQUE (slug);


--
-- Name: products products_slug_key118; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key118 UNIQUE (slug);


--
-- Name: products products_slug_key119; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key119 UNIQUE (slug);


--
-- Name: products products_slug_key12; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key12 UNIQUE (slug);


--
-- Name: products products_slug_key120; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key120 UNIQUE (slug);


--
-- Name: products products_slug_key121; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key121 UNIQUE (slug);


--
-- Name: products products_slug_key122; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key122 UNIQUE (slug);


--
-- Name: products products_slug_key123; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key123 UNIQUE (slug);


--
-- Name: products products_slug_key124; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key124 UNIQUE (slug);


--
-- Name: products products_slug_key125; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key125 UNIQUE (slug);


--
-- Name: products products_slug_key126; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key126 UNIQUE (slug);


--
-- Name: products products_slug_key127; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key127 UNIQUE (slug);


--
-- Name: products products_slug_key128; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key128 UNIQUE (slug);


--
-- Name: products products_slug_key129; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key129 UNIQUE (slug);


--
-- Name: products products_slug_key13; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key13 UNIQUE (slug);


--
-- Name: products products_slug_key130; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key130 UNIQUE (slug);


--
-- Name: products products_slug_key131; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key131 UNIQUE (slug);


--
-- Name: products products_slug_key132; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key132 UNIQUE (slug);


--
-- Name: products products_slug_key133; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key133 UNIQUE (slug);


--
-- Name: products products_slug_key134; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key134 UNIQUE (slug);


--
-- Name: products products_slug_key135; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key135 UNIQUE (slug);


--
-- Name: products products_slug_key136; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key136 UNIQUE (slug);


--
-- Name: products products_slug_key137; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key137 UNIQUE (slug);


--
-- Name: products products_slug_key138; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key138 UNIQUE (slug);


--
-- Name: products products_slug_key139; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key139 UNIQUE (slug);


--
-- Name: products products_slug_key14; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key14 UNIQUE (slug);


--
-- Name: products products_slug_key140; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key140 UNIQUE (slug);


--
-- Name: products products_slug_key141; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key141 UNIQUE (slug);


--
-- Name: products products_slug_key142; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key142 UNIQUE (slug);


--
-- Name: products products_slug_key143; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key143 UNIQUE (slug);


--
-- Name: products products_slug_key144; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key144 UNIQUE (slug);


--
-- Name: products products_slug_key145; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key145 UNIQUE (slug);


--
-- Name: products products_slug_key146; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key146 UNIQUE (slug);


--
-- Name: products products_slug_key147; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key147 UNIQUE (slug);


--
-- Name: products products_slug_key148; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key148 UNIQUE (slug);


--
-- Name: products products_slug_key149; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key149 UNIQUE (slug);


--
-- Name: products products_slug_key15; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key15 UNIQUE (slug);


--
-- Name: products products_slug_key150; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key150 UNIQUE (slug);


--
-- Name: products products_slug_key151; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key151 UNIQUE (slug);


--
-- Name: products products_slug_key152; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key152 UNIQUE (slug);


--
-- Name: products products_slug_key153; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key153 UNIQUE (slug);


--
-- Name: products products_slug_key154; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key154 UNIQUE (slug);


--
-- Name: products products_slug_key155; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key155 UNIQUE (slug);


--
-- Name: products products_slug_key156; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key156 UNIQUE (slug);


--
-- Name: products products_slug_key157; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key157 UNIQUE (slug);


--
-- Name: products products_slug_key158; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key158 UNIQUE (slug);


--
-- Name: products products_slug_key159; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key159 UNIQUE (slug);


--
-- Name: products products_slug_key16; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key16 UNIQUE (slug);


--
-- Name: products products_slug_key160; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key160 UNIQUE (slug);


--
-- Name: products products_slug_key161; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key161 UNIQUE (slug);


--
-- Name: products products_slug_key162; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key162 UNIQUE (slug);


--
-- Name: products products_slug_key163; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key163 UNIQUE (slug);


--
-- Name: products products_slug_key164; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key164 UNIQUE (slug);


--
-- Name: products products_slug_key165; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key165 UNIQUE (slug);


--
-- Name: products products_slug_key166; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key166 UNIQUE (slug);


--
-- Name: products products_slug_key167; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key167 UNIQUE (slug);


--
-- Name: products products_slug_key168; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key168 UNIQUE (slug);


--
-- Name: products products_slug_key169; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key169 UNIQUE (slug);


--
-- Name: products products_slug_key17; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key17 UNIQUE (slug);


--
-- Name: products products_slug_key170; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key170 UNIQUE (slug);


--
-- Name: products products_slug_key171; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key171 UNIQUE (slug);


--
-- Name: products products_slug_key172; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key172 UNIQUE (slug);


--
-- Name: products products_slug_key173; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key173 UNIQUE (slug);


--
-- Name: products products_slug_key174; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key174 UNIQUE (slug);


--
-- Name: products products_slug_key175; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key175 UNIQUE (slug);


--
-- Name: products products_slug_key176; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key176 UNIQUE (slug);


--
-- Name: products products_slug_key177; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key177 UNIQUE (slug);


--
-- Name: products products_slug_key178; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key178 UNIQUE (slug);


--
-- Name: products products_slug_key179; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key179 UNIQUE (slug);


--
-- Name: products products_slug_key18; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key18 UNIQUE (slug);


--
-- Name: products products_slug_key180; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key180 UNIQUE (slug);


--
-- Name: products products_slug_key181; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key181 UNIQUE (slug);


--
-- Name: products products_slug_key182; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key182 UNIQUE (slug);


--
-- Name: products products_slug_key183; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key183 UNIQUE (slug);


--
-- Name: products products_slug_key184; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key184 UNIQUE (slug);


--
-- Name: products products_slug_key185; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key185 UNIQUE (slug);


--
-- Name: products products_slug_key186; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key186 UNIQUE (slug);


--
-- Name: products products_slug_key187; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key187 UNIQUE (slug);


--
-- Name: products products_slug_key188; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key188 UNIQUE (slug);


--
-- Name: products products_slug_key189; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key189 UNIQUE (slug);


--
-- Name: products products_slug_key19; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key19 UNIQUE (slug);


--
-- Name: products products_slug_key190; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key190 UNIQUE (slug);


--
-- Name: products products_slug_key191; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key191 UNIQUE (slug);


--
-- Name: products products_slug_key192; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key192 UNIQUE (slug);


--
-- Name: products products_slug_key193; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key193 UNIQUE (slug);


--
-- Name: products products_slug_key194; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key194 UNIQUE (slug);


--
-- Name: products products_slug_key195; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key195 UNIQUE (slug);


--
-- Name: products products_slug_key196; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key196 UNIQUE (slug);


--
-- Name: products products_slug_key197; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key197 UNIQUE (slug);


--
-- Name: products products_slug_key198; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key198 UNIQUE (slug);


--
-- Name: products products_slug_key199; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key199 UNIQUE (slug);


--
-- Name: products products_slug_key2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key2 UNIQUE (slug);


--
-- Name: products products_slug_key20; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key20 UNIQUE (slug);


--
-- Name: products products_slug_key200; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key200 UNIQUE (slug);


--
-- Name: products products_slug_key201; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key201 UNIQUE (slug);


--
-- Name: products products_slug_key202; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key202 UNIQUE (slug);


--
-- Name: products products_slug_key203; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key203 UNIQUE (slug);


--
-- Name: products products_slug_key204; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key204 UNIQUE (slug);


--
-- Name: products products_slug_key205; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key205 UNIQUE (slug);


--
-- Name: products products_slug_key206; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key206 UNIQUE (slug);


--
-- Name: products products_slug_key207; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key207 UNIQUE (slug);


--
-- Name: products products_slug_key208; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key208 UNIQUE (slug);


--
-- Name: products products_slug_key209; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key209 UNIQUE (slug);


--
-- Name: products products_slug_key21; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key21 UNIQUE (slug);


--
-- Name: products products_slug_key210; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key210 UNIQUE (slug);


--
-- Name: products products_slug_key211; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key211 UNIQUE (slug);


--
-- Name: products products_slug_key212; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key212 UNIQUE (slug);


--
-- Name: products products_slug_key213; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key213 UNIQUE (slug);


--
-- Name: products products_slug_key214; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key214 UNIQUE (slug);


--
-- Name: products products_slug_key215; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key215 UNIQUE (slug);


--
-- Name: products products_slug_key216; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key216 UNIQUE (slug);


--
-- Name: products products_slug_key217; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key217 UNIQUE (slug);


--
-- Name: products products_slug_key218; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key218 UNIQUE (slug);


--
-- Name: products products_slug_key219; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key219 UNIQUE (slug);


--
-- Name: products products_slug_key22; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key22 UNIQUE (slug);


--
-- Name: products products_slug_key220; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key220 UNIQUE (slug);


--
-- Name: products products_slug_key221; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key221 UNIQUE (slug);


--
-- Name: products products_slug_key222; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key222 UNIQUE (slug);


--
-- Name: products products_slug_key223; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key223 UNIQUE (slug);


--
-- Name: products products_slug_key224; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key224 UNIQUE (slug);


--
-- Name: products products_slug_key225; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key225 UNIQUE (slug);


--
-- Name: products products_slug_key226; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key226 UNIQUE (slug);


--
-- Name: products products_slug_key227; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key227 UNIQUE (slug);


--
-- Name: products products_slug_key228; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key228 UNIQUE (slug);


--
-- Name: products products_slug_key229; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key229 UNIQUE (slug);


--
-- Name: products products_slug_key23; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key23 UNIQUE (slug);


--
-- Name: products products_slug_key230; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key230 UNIQUE (slug);


--
-- Name: products products_slug_key231; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key231 UNIQUE (slug);


--
-- Name: products products_slug_key232; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key232 UNIQUE (slug);


--
-- Name: products products_slug_key233; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key233 UNIQUE (slug);


--
-- Name: products products_slug_key234; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key234 UNIQUE (slug);


--
-- Name: products products_slug_key235; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key235 UNIQUE (slug);


--
-- Name: products products_slug_key236; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key236 UNIQUE (slug);


--
-- Name: products products_slug_key237; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key237 UNIQUE (slug);


--
-- Name: products products_slug_key238; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key238 UNIQUE (slug);


--
-- Name: products products_slug_key239; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key239 UNIQUE (slug);


--
-- Name: products products_slug_key24; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key24 UNIQUE (slug);


--
-- Name: products products_slug_key240; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key240 UNIQUE (slug);


--
-- Name: products products_slug_key241; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key241 UNIQUE (slug);


--
-- Name: products products_slug_key242; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key242 UNIQUE (slug);


--
-- Name: products products_slug_key243; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key243 UNIQUE (slug);


--
-- Name: products products_slug_key244; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key244 UNIQUE (slug);


--
-- Name: products products_slug_key245; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key245 UNIQUE (slug);


--
-- Name: products products_slug_key246; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key246 UNIQUE (slug);


--
-- Name: products products_slug_key247; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key247 UNIQUE (slug);


--
-- Name: products products_slug_key248; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key248 UNIQUE (slug);


--
-- Name: products products_slug_key249; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key249 UNIQUE (slug);


--
-- Name: products products_slug_key25; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key25 UNIQUE (slug);


--
-- Name: products products_slug_key250; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key250 UNIQUE (slug);


--
-- Name: products products_slug_key251; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key251 UNIQUE (slug);


--
-- Name: products products_slug_key252; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key252 UNIQUE (slug);


--
-- Name: products products_slug_key253; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key253 UNIQUE (slug);


--
-- Name: products products_slug_key254; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key254 UNIQUE (slug);


--
-- Name: products products_slug_key255; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key255 UNIQUE (slug);


--
-- Name: products products_slug_key256; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key256 UNIQUE (slug);


--
-- Name: products products_slug_key257; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key257 UNIQUE (slug);


--
-- Name: products products_slug_key258; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key258 UNIQUE (slug);


--
-- Name: products products_slug_key259; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key259 UNIQUE (slug);


--
-- Name: products products_slug_key26; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key26 UNIQUE (slug);


--
-- Name: products products_slug_key260; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key260 UNIQUE (slug);


--
-- Name: products products_slug_key261; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key261 UNIQUE (slug);


--
-- Name: products products_slug_key262; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key262 UNIQUE (slug);


--
-- Name: products products_slug_key263; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key263 UNIQUE (slug);


--
-- Name: products products_slug_key264; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key264 UNIQUE (slug);


--
-- Name: products products_slug_key265; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key265 UNIQUE (slug);


--
-- Name: products products_slug_key266; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key266 UNIQUE (slug);


--
-- Name: products products_slug_key267; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key267 UNIQUE (slug);


--
-- Name: products products_slug_key268; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key268 UNIQUE (slug);


--
-- Name: products products_slug_key269; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key269 UNIQUE (slug);


--
-- Name: products products_slug_key27; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key27 UNIQUE (slug);


--
-- Name: products products_slug_key270; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key270 UNIQUE (slug);


--
-- Name: products products_slug_key271; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key271 UNIQUE (slug);


--
-- Name: products products_slug_key272; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key272 UNIQUE (slug);


--
-- Name: products products_slug_key273; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key273 UNIQUE (slug);


--
-- Name: products products_slug_key274; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key274 UNIQUE (slug);


--
-- Name: products products_slug_key275; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key275 UNIQUE (slug);


--
-- Name: products products_slug_key276; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key276 UNIQUE (slug);


--
-- Name: products products_slug_key277; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key277 UNIQUE (slug);


--
-- Name: products products_slug_key278; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key278 UNIQUE (slug);


--
-- Name: products products_slug_key279; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key279 UNIQUE (slug);


--
-- Name: products products_slug_key28; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key28 UNIQUE (slug);


--
-- Name: products products_slug_key280; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key280 UNIQUE (slug);


--
-- Name: products products_slug_key281; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key281 UNIQUE (slug);


--
-- Name: products products_slug_key282; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key282 UNIQUE (slug);


--
-- Name: products products_slug_key283; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key283 UNIQUE (slug);


--
-- Name: products products_slug_key284; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key284 UNIQUE (slug);


--
-- Name: products products_slug_key285; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key285 UNIQUE (slug);


--
-- Name: products products_slug_key286; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key286 UNIQUE (slug);


--
-- Name: products products_slug_key287; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key287 UNIQUE (slug);


--
-- Name: products products_slug_key288; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key288 UNIQUE (slug);


--
-- Name: products products_slug_key289; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key289 UNIQUE (slug);


--
-- Name: products products_slug_key29; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key29 UNIQUE (slug);


--
-- Name: products products_slug_key290; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key290 UNIQUE (slug);


--
-- Name: products products_slug_key291; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key291 UNIQUE (slug);


--
-- Name: products products_slug_key292; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key292 UNIQUE (slug);


--
-- Name: products products_slug_key293; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key293 UNIQUE (slug);


--
-- Name: products products_slug_key294; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key294 UNIQUE (slug);


--
-- Name: products products_slug_key295; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key295 UNIQUE (slug);


--
-- Name: products products_slug_key296; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key296 UNIQUE (slug);


--
-- Name: products products_slug_key297; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key297 UNIQUE (slug);


--
-- Name: products products_slug_key298; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key298 UNIQUE (slug);


--
-- Name: products products_slug_key299; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key299 UNIQUE (slug);


--
-- Name: products products_slug_key3; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key3 UNIQUE (slug);


--
-- Name: products products_slug_key30; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key30 UNIQUE (slug);


--
-- Name: products products_slug_key300; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key300 UNIQUE (slug);


--
-- Name: products products_slug_key301; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key301 UNIQUE (slug);


--
-- Name: products products_slug_key302; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key302 UNIQUE (slug);


--
-- Name: products products_slug_key303; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key303 UNIQUE (slug);


--
-- Name: products products_slug_key304; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key304 UNIQUE (slug);


--
-- Name: products products_slug_key305; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key305 UNIQUE (slug);


--
-- Name: products products_slug_key306; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key306 UNIQUE (slug);


--
-- Name: products products_slug_key307; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key307 UNIQUE (slug);


--
-- Name: products products_slug_key308; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key308 UNIQUE (slug);


--
-- Name: products products_slug_key309; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key309 UNIQUE (slug);


--
-- Name: products products_slug_key31; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key31 UNIQUE (slug);


--
-- Name: products products_slug_key310; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key310 UNIQUE (slug);


--
-- Name: products products_slug_key311; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key311 UNIQUE (slug);


--
-- Name: products products_slug_key312; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key312 UNIQUE (slug);


--
-- Name: products products_slug_key313; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key313 UNIQUE (slug);


--
-- Name: products products_slug_key314; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key314 UNIQUE (slug);


--
-- Name: products products_slug_key315; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key315 UNIQUE (slug);


--
-- Name: products products_slug_key316; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key316 UNIQUE (slug);


--
-- Name: products products_slug_key317; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key317 UNIQUE (slug);


--
-- Name: products products_slug_key318; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key318 UNIQUE (slug);


--
-- Name: products products_slug_key319; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key319 UNIQUE (slug);


--
-- Name: products products_slug_key32; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key32 UNIQUE (slug);


--
-- Name: products products_slug_key320; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key320 UNIQUE (slug);


--
-- Name: products products_slug_key321; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key321 UNIQUE (slug);


--
-- Name: products products_slug_key322; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key322 UNIQUE (slug);


--
-- Name: products products_slug_key323; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key323 UNIQUE (slug);


--
-- Name: products products_slug_key324; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key324 UNIQUE (slug);


--
-- Name: products products_slug_key325; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key325 UNIQUE (slug);


--
-- Name: products products_slug_key326; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key326 UNIQUE (slug);


--
-- Name: products products_slug_key327; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key327 UNIQUE (slug);


--
-- Name: products products_slug_key328; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key328 UNIQUE (slug);


--
-- Name: products products_slug_key329; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key329 UNIQUE (slug);


--
-- Name: products products_slug_key33; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key33 UNIQUE (slug);


--
-- Name: products products_slug_key330; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key330 UNIQUE (slug);


--
-- Name: products products_slug_key331; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key331 UNIQUE (slug);


--
-- Name: products products_slug_key332; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key332 UNIQUE (slug);


--
-- Name: products products_slug_key333; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key333 UNIQUE (slug);


--
-- Name: products products_slug_key334; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key334 UNIQUE (slug);


--
-- Name: products products_slug_key335; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key335 UNIQUE (slug);


--
-- Name: products products_slug_key336; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key336 UNIQUE (slug);


--
-- Name: products products_slug_key337; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key337 UNIQUE (slug);


--
-- Name: products products_slug_key338; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key338 UNIQUE (slug);


--
-- Name: products products_slug_key339; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key339 UNIQUE (slug);


--
-- Name: products products_slug_key34; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key34 UNIQUE (slug);


--
-- Name: products products_slug_key340; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key340 UNIQUE (slug);


--
-- Name: products products_slug_key341; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key341 UNIQUE (slug);


--
-- Name: products products_slug_key342; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key342 UNIQUE (slug);


--
-- Name: products products_slug_key343; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key343 UNIQUE (slug);


--
-- Name: products products_slug_key344; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key344 UNIQUE (slug);


--
-- Name: products products_slug_key345; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key345 UNIQUE (slug);


--
-- Name: products products_slug_key346; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key346 UNIQUE (slug);


--
-- Name: products products_slug_key347; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key347 UNIQUE (slug);


--
-- Name: products products_slug_key348; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key348 UNIQUE (slug);


--
-- Name: products products_slug_key349; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key349 UNIQUE (slug);


--
-- Name: products products_slug_key35; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key35 UNIQUE (slug);


--
-- Name: products products_slug_key350; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key350 UNIQUE (slug);


--
-- Name: products products_slug_key351; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key351 UNIQUE (slug);


--
-- Name: products products_slug_key352; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key352 UNIQUE (slug);


--
-- Name: products products_slug_key353; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key353 UNIQUE (slug);


--
-- Name: products products_slug_key354; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key354 UNIQUE (slug);


--
-- Name: products products_slug_key355; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key355 UNIQUE (slug);


--
-- Name: products products_slug_key356; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key356 UNIQUE (slug);


--
-- Name: products products_slug_key357; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key357 UNIQUE (slug);


--
-- Name: products products_slug_key358; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key358 UNIQUE (slug);


--
-- Name: products products_slug_key359; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key359 UNIQUE (slug);


--
-- Name: products products_slug_key36; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key36 UNIQUE (slug);


--
-- Name: products products_slug_key360; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key360 UNIQUE (slug);


--
-- Name: products products_slug_key361; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key361 UNIQUE (slug);


--
-- Name: products products_slug_key362; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key362 UNIQUE (slug);


--
-- Name: products products_slug_key363; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key363 UNIQUE (slug);


--
-- Name: products products_slug_key364; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key364 UNIQUE (slug);


--
-- Name: products products_slug_key365; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key365 UNIQUE (slug);


--
-- Name: products products_slug_key366; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key366 UNIQUE (slug);


--
-- Name: products products_slug_key367; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key367 UNIQUE (slug);


--
-- Name: products products_slug_key368; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key368 UNIQUE (slug);


--
-- Name: products products_slug_key369; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key369 UNIQUE (slug);


--
-- Name: products products_slug_key37; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key37 UNIQUE (slug);


--
-- Name: products products_slug_key370; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key370 UNIQUE (slug);


--
-- Name: products products_slug_key371; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key371 UNIQUE (slug);


--
-- Name: products products_slug_key372; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key372 UNIQUE (slug);


--
-- Name: products products_slug_key373; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key373 UNIQUE (slug);


--
-- Name: products products_slug_key374; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key374 UNIQUE (slug);


--
-- Name: products products_slug_key375; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key375 UNIQUE (slug);


--
-- Name: products products_slug_key376; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key376 UNIQUE (slug);


--
-- Name: products products_slug_key377; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key377 UNIQUE (slug);


--
-- Name: products products_slug_key378; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key378 UNIQUE (slug);


--
-- Name: products products_slug_key379; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key379 UNIQUE (slug);


--
-- Name: products products_slug_key38; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key38 UNIQUE (slug);


--
-- Name: products products_slug_key380; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key380 UNIQUE (slug);


--
-- Name: products products_slug_key381; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key381 UNIQUE (slug);


--
-- Name: products products_slug_key382; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key382 UNIQUE (slug);


--
-- Name: products products_slug_key383; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key383 UNIQUE (slug);


--
-- Name: products products_slug_key384; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key384 UNIQUE (slug);


--
-- Name: products products_slug_key385; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key385 UNIQUE (slug);


--
-- Name: products products_slug_key386; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key386 UNIQUE (slug);


--
-- Name: products products_slug_key387; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key387 UNIQUE (slug);


--
-- Name: products products_slug_key388; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key388 UNIQUE (slug);


--
-- Name: products products_slug_key389; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key389 UNIQUE (slug);


--
-- Name: products products_slug_key39; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key39 UNIQUE (slug);


--
-- Name: products products_slug_key390; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key390 UNIQUE (slug);


--
-- Name: products products_slug_key391; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key391 UNIQUE (slug);


--
-- Name: products products_slug_key392; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key392 UNIQUE (slug);


--
-- Name: products products_slug_key393; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key393 UNIQUE (slug);


--
-- Name: products products_slug_key394; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key394 UNIQUE (slug);


--
-- Name: products products_slug_key395; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key395 UNIQUE (slug);


--
-- Name: products products_slug_key396; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key396 UNIQUE (slug);


--
-- Name: products products_slug_key397; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key397 UNIQUE (slug);


--
-- Name: products products_slug_key398; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key398 UNIQUE (slug);


--
-- Name: products products_slug_key399; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key399 UNIQUE (slug);


--
-- Name: products products_slug_key4; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key4 UNIQUE (slug);


--
-- Name: products products_slug_key40; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key40 UNIQUE (slug);


--
-- Name: products products_slug_key400; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key400 UNIQUE (slug);


--
-- Name: products products_slug_key401; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key401 UNIQUE (slug);


--
-- Name: products products_slug_key402; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key402 UNIQUE (slug);


--
-- Name: products products_slug_key403; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key403 UNIQUE (slug);


--
-- Name: products products_slug_key404; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key404 UNIQUE (slug);


--
-- Name: products products_slug_key405; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key405 UNIQUE (slug);


--
-- Name: products products_slug_key406; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key406 UNIQUE (slug);


--
-- Name: products products_slug_key407; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key407 UNIQUE (slug);


--
-- Name: products products_slug_key408; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key408 UNIQUE (slug);


--
-- Name: products products_slug_key409; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key409 UNIQUE (slug);


--
-- Name: products products_slug_key41; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key41 UNIQUE (slug);


--
-- Name: products products_slug_key410; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key410 UNIQUE (slug);


--
-- Name: products products_slug_key411; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key411 UNIQUE (slug);


--
-- Name: products products_slug_key412; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key412 UNIQUE (slug);


--
-- Name: products products_slug_key413; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key413 UNIQUE (slug);


--
-- Name: products products_slug_key414; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key414 UNIQUE (slug);


--
-- Name: products products_slug_key415; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key415 UNIQUE (slug);


--
-- Name: products products_slug_key416; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key416 UNIQUE (slug);


--
-- Name: products products_slug_key417; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key417 UNIQUE (slug);


--
-- Name: products products_slug_key418; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key418 UNIQUE (slug);


--
-- Name: products products_slug_key419; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key419 UNIQUE (slug);


--
-- Name: products products_slug_key42; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key42 UNIQUE (slug);


--
-- Name: products products_slug_key420; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key420 UNIQUE (slug);


--
-- Name: products products_slug_key421; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key421 UNIQUE (slug);


--
-- Name: products products_slug_key422; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key422 UNIQUE (slug);


--
-- Name: products products_slug_key423; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key423 UNIQUE (slug);


--
-- Name: products products_slug_key424; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key424 UNIQUE (slug);


--
-- Name: products products_slug_key425; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key425 UNIQUE (slug);


--
-- Name: products products_slug_key426; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key426 UNIQUE (slug);


--
-- Name: products products_slug_key427; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key427 UNIQUE (slug);


--
-- Name: products products_slug_key428; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key428 UNIQUE (slug);


--
-- Name: products products_slug_key429; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key429 UNIQUE (slug);


--
-- Name: products products_slug_key43; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key43 UNIQUE (slug);


--
-- Name: products products_slug_key430; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key430 UNIQUE (slug);


--
-- Name: products products_slug_key431; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key431 UNIQUE (slug);


--
-- Name: products products_slug_key432; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key432 UNIQUE (slug);


--
-- Name: products products_slug_key433; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key433 UNIQUE (slug);


--
-- Name: products products_slug_key434; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key434 UNIQUE (slug);


--
-- Name: products products_slug_key435; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key435 UNIQUE (slug);


--
-- Name: products products_slug_key436; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key436 UNIQUE (slug);


--
-- Name: products products_slug_key437; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key437 UNIQUE (slug);


--
-- Name: products products_slug_key438; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key438 UNIQUE (slug);


--
-- Name: products products_slug_key439; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key439 UNIQUE (slug);


--
-- Name: products products_slug_key44; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key44 UNIQUE (slug);


--
-- Name: products products_slug_key440; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key440 UNIQUE (slug);


--
-- Name: products products_slug_key441; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key441 UNIQUE (slug);


--
-- Name: products products_slug_key442; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key442 UNIQUE (slug);


--
-- Name: products products_slug_key443; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key443 UNIQUE (slug);


--
-- Name: products products_slug_key444; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key444 UNIQUE (slug);


--
-- Name: products products_slug_key445; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key445 UNIQUE (slug);


--
-- Name: products products_slug_key446; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key446 UNIQUE (slug);


--
-- Name: products products_slug_key447; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key447 UNIQUE (slug);


--
-- Name: products products_slug_key448; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key448 UNIQUE (slug);


--
-- Name: products products_slug_key449; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key449 UNIQUE (slug);


--
-- Name: products products_slug_key45; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key45 UNIQUE (slug);


--
-- Name: products products_slug_key450; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key450 UNIQUE (slug);


--
-- Name: products products_slug_key451; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key451 UNIQUE (slug);


--
-- Name: products products_slug_key452; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key452 UNIQUE (slug);


--
-- Name: products products_slug_key453; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key453 UNIQUE (slug);


--
-- Name: products products_slug_key454; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key454 UNIQUE (slug);


--
-- Name: products products_slug_key455; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key455 UNIQUE (slug);


--
-- Name: products products_slug_key456; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key456 UNIQUE (slug);


--
-- Name: products products_slug_key457; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key457 UNIQUE (slug);


--
-- Name: products products_slug_key458; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key458 UNIQUE (slug);


--
-- Name: products products_slug_key459; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key459 UNIQUE (slug);


--
-- Name: products products_slug_key46; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key46 UNIQUE (slug);


--
-- Name: products products_slug_key460; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key460 UNIQUE (slug);


--
-- Name: products products_slug_key461; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key461 UNIQUE (slug);


--
-- Name: products products_slug_key462; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key462 UNIQUE (slug);


--
-- Name: products products_slug_key463; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key463 UNIQUE (slug);


--
-- Name: products products_slug_key464; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key464 UNIQUE (slug);


--
-- Name: products products_slug_key465; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key465 UNIQUE (slug);


--
-- Name: products products_slug_key466; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key466 UNIQUE (slug);


--
-- Name: products products_slug_key467; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key467 UNIQUE (slug);


--
-- Name: products products_slug_key468; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key468 UNIQUE (slug);


--
-- Name: products products_slug_key469; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key469 UNIQUE (slug);


--
-- Name: products products_slug_key47; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key47 UNIQUE (slug);


--
-- Name: products products_slug_key470; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key470 UNIQUE (slug);


--
-- Name: products products_slug_key471; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key471 UNIQUE (slug);


--
-- Name: products products_slug_key472; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key472 UNIQUE (slug);


--
-- Name: products products_slug_key473; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key473 UNIQUE (slug);


--
-- Name: products products_slug_key474; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key474 UNIQUE (slug);


--
-- Name: products products_slug_key475; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key475 UNIQUE (slug);


--
-- Name: products products_slug_key476; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key476 UNIQUE (slug);


--
-- Name: products products_slug_key477; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key477 UNIQUE (slug);


--
-- Name: products products_slug_key478; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key478 UNIQUE (slug);


--
-- Name: products products_slug_key479; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key479 UNIQUE (slug);


--
-- Name: products products_slug_key48; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key48 UNIQUE (slug);


--
-- Name: products products_slug_key480; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key480 UNIQUE (slug);


--
-- Name: products products_slug_key481; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key481 UNIQUE (slug);


--
-- Name: products products_slug_key482; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key482 UNIQUE (slug);


--
-- Name: products products_slug_key483; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key483 UNIQUE (slug);


--
-- Name: products products_slug_key484; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key484 UNIQUE (slug);


--
-- Name: products products_slug_key485; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key485 UNIQUE (slug);


--
-- Name: products products_slug_key486; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key486 UNIQUE (slug);


--
-- Name: products products_slug_key487; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key487 UNIQUE (slug);


--
-- Name: products products_slug_key488; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key488 UNIQUE (slug);


--
-- Name: products products_slug_key489; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key489 UNIQUE (slug);


--
-- Name: products products_slug_key49; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key49 UNIQUE (slug);


--
-- Name: products products_slug_key490; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key490 UNIQUE (slug);


--
-- Name: products products_slug_key491; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key491 UNIQUE (slug);


--
-- Name: products products_slug_key492; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key492 UNIQUE (slug);


--
-- Name: products products_slug_key493; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key493 UNIQUE (slug);


--
-- Name: products products_slug_key494; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key494 UNIQUE (slug);


--
-- Name: products products_slug_key495; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key495 UNIQUE (slug);


--
-- Name: products products_slug_key496; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key496 UNIQUE (slug);


--
-- Name: products products_slug_key497; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key497 UNIQUE (slug);


--
-- Name: products products_slug_key498; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key498 UNIQUE (slug);


--
-- Name: products products_slug_key499; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key499 UNIQUE (slug);


--
-- Name: products products_slug_key5; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key5 UNIQUE (slug);


--
-- Name: products products_slug_key50; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key50 UNIQUE (slug);


--
-- Name: products products_slug_key500; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key500 UNIQUE (slug);


--
-- Name: products products_slug_key501; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key501 UNIQUE (slug);


--
-- Name: products products_slug_key502; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key502 UNIQUE (slug);


--
-- Name: products products_slug_key503; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key503 UNIQUE (slug);


--
-- Name: products products_slug_key504; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key504 UNIQUE (slug);


--
-- Name: products products_slug_key505; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key505 UNIQUE (slug);


--
-- Name: products products_slug_key506; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key506 UNIQUE (slug);


--
-- Name: products products_slug_key507; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key507 UNIQUE (slug);


--
-- Name: products products_slug_key508; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key508 UNIQUE (slug);


--
-- Name: products products_slug_key509; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key509 UNIQUE (slug);


--
-- Name: products products_slug_key51; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key51 UNIQUE (slug);


--
-- Name: products products_slug_key510; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key510 UNIQUE (slug);


--
-- Name: products products_slug_key511; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key511 UNIQUE (slug);


--
-- Name: products products_slug_key512; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key512 UNIQUE (slug);


--
-- Name: products products_slug_key513; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key513 UNIQUE (slug);


--
-- Name: products products_slug_key514; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key514 UNIQUE (slug);


--
-- Name: products products_slug_key515; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key515 UNIQUE (slug);


--
-- Name: products products_slug_key516; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key516 UNIQUE (slug);


--
-- Name: products products_slug_key517; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key517 UNIQUE (slug);


--
-- Name: products products_slug_key518; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key518 UNIQUE (slug);


--
-- Name: products products_slug_key519; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key519 UNIQUE (slug);


--
-- Name: products products_slug_key52; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key52 UNIQUE (slug);


--
-- Name: products products_slug_key520; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key520 UNIQUE (slug);


--
-- Name: products products_slug_key521; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key521 UNIQUE (slug);


--
-- Name: products products_slug_key522; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key522 UNIQUE (slug);


--
-- Name: products products_slug_key523; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key523 UNIQUE (slug);


--
-- Name: products products_slug_key524; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key524 UNIQUE (slug);


--
-- Name: products products_slug_key525; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key525 UNIQUE (slug);


--
-- Name: products products_slug_key526; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key526 UNIQUE (slug);


--
-- Name: products products_slug_key527; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key527 UNIQUE (slug);


--
-- Name: products products_slug_key528; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key528 UNIQUE (slug);


--
-- Name: products products_slug_key529; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key529 UNIQUE (slug);


--
-- Name: products products_slug_key53; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key53 UNIQUE (slug);


--
-- Name: products products_slug_key530; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key530 UNIQUE (slug);


--
-- Name: products products_slug_key531; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key531 UNIQUE (slug);


--
-- Name: products products_slug_key532; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key532 UNIQUE (slug);


--
-- Name: products products_slug_key533; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key533 UNIQUE (slug);


--
-- Name: products products_slug_key534; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key534 UNIQUE (slug);


--
-- Name: products products_slug_key535; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key535 UNIQUE (slug);


--
-- Name: products products_slug_key536; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key536 UNIQUE (slug);


--
-- Name: products products_slug_key537; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key537 UNIQUE (slug);


--
-- Name: products products_slug_key538; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key538 UNIQUE (slug);


--
-- Name: products products_slug_key539; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key539 UNIQUE (slug);


--
-- Name: products products_slug_key54; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key54 UNIQUE (slug);


--
-- Name: products products_slug_key540; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key540 UNIQUE (slug);


--
-- Name: products products_slug_key541; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key541 UNIQUE (slug);


--
-- Name: products products_slug_key542; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key542 UNIQUE (slug);


--
-- Name: products products_slug_key543; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key543 UNIQUE (slug);


--
-- Name: products products_slug_key544; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key544 UNIQUE (slug);


--
-- Name: products products_slug_key545; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key545 UNIQUE (slug);


--
-- Name: products products_slug_key546; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key546 UNIQUE (slug);


--
-- Name: products products_slug_key547; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key547 UNIQUE (slug);


--
-- Name: products products_slug_key548; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key548 UNIQUE (slug);


--
-- Name: products products_slug_key549; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key549 UNIQUE (slug);


--
-- Name: products products_slug_key55; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key55 UNIQUE (slug);


--
-- Name: products products_slug_key550; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key550 UNIQUE (slug);


--
-- Name: products products_slug_key551; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key551 UNIQUE (slug);


--
-- Name: products products_slug_key552; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key552 UNIQUE (slug);


--
-- Name: products products_slug_key553; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key553 UNIQUE (slug);


--
-- Name: products products_slug_key554; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key554 UNIQUE (slug);


--
-- Name: products products_slug_key555; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key555 UNIQUE (slug);


--
-- Name: products products_slug_key556; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key556 UNIQUE (slug);


--
-- Name: products products_slug_key557; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key557 UNIQUE (slug);


--
-- Name: products products_slug_key558; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key558 UNIQUE (slug);


--
-- Name: products products_slug_key559; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key559 UNIQUE (slug);


--
-- Name: products products_slug_key56; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key56 UNIQUE (slug);


--
-- Name: products products_slug_key560; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key560 UNIQUE (slug);


--
-- Name: products products_slug_key561; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key561 UNIQUE (slug);


--
-- Name: products products_slug_key562; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key562 UNIQUE (slug);


--
-- Name: products products_slug_key563; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key563 UNIQUE (slug);


--
-- Name: products products_slug_key564; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key564 UNIQUE (slug);


--
-- Name: products products_slug_key565; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key565 UNIQUE (slug);


--
-- Name: products products_slug_key566; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key566 UNIQUE (slug);


--
-- Name: products products_slug_key567; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key567 UNIQUE (slug);


--
-- Name: products products_slug_key568; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key568 UNIQUE (slug);


--
-- Name: products products_slug_key569; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key569 UNIQUE (slug);


--
-- Name: products products_slug_key57; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key57 UNIQUE (slug);


--
-- Name: products products_slug_key570; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key570 UNIQUE (slug);


--
-- Name: products products_slug_key571; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key571 UNIQUE (slug);


--
-- Name: products products_slug_key572; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key572 UNIQUE (slug);


--
-- Name: products products_slug_key573; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key573 UNIQUE (slug);


--
-- Name: products products_slug_key574; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key574 UNIQUE (slug);


--
-- Name: products products_slug_key575; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key575 UNIQUE (slug);


--
-- Name: products products_slug_key576; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key576 UNIQUE (slug);


--
-- Name: products products_slug_key577; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key577 UNIQUE (slug);


--
-- Name: products products_slug_key578; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key578 UNIQUE (slug);


--
-- Name: products products_slug_key579; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key579 UNIQUE (slug);


--
-- Name: products products_slug_key58; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key58 UNIQUE (slug);


--
-- Name: products products_slug_key580; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key580 UNIQUE (slug);


--
-- Name: products products_slug_key581; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key581 UNIQUE (slug);


--
-- Name: products products_slug_key582; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key582 UNIQUE (slug);


--
-- Name: products products_slug_key583; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key583 UNIQUE (slug);


--
-- Name: products products_slug_key584; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key584 UNIQUE (slug);


--
-- Name: products products_slug_key585; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key585 UNIQUE (slug);


--
-- Name: products products_slug_key586; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key586 UNIQUE (slug);


--
-- Name: products products_slug_key587; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key587 UNIQUE (slug);


--
-- Name: products products_slug_key588; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key588 UNIQUE (slug);


--
-- Name: products products_slug_key589; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key589 UNIQUE (slug);


--
-- Name: products products_slug_key59; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key59 UNIQUE (slug);


--
-- Name: products products_slug_key590; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key590 UNIQUE (slug);


--
-- Name: products products_slug_key591; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key591 UNIQUE (slug);


--
-- Name: products products_slug_key592; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key592 UNIQUE (slug);


--
-- Name: products products_slug_key593; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key593 UNIQUE (slug);


--
-- Name: products products_slug_key594; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key594 UNIQUE (slug);


--
-- Name: products products_slug_key595; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key595 UNIQUE (slug);


--
-- Name: products products_slug_key596; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key596 UNIQUE (slug);


--
-- Name: products products_slug_key597; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key597 UNIQUE (slug);


--
-- Name: products products_slug_key598; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key598 UNIQUE (slug);


--
-- Name: products products_slug_key599; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key599 UNIQUE (slug);


--
-- Name: products products_slug_key6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key6 UNIQUE (slug);


--
-- Name: products products_slug_key60; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key60 UNIQUE (slug);


--
-- Name: products products_slug_key600; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key600 UNIQUE (slug);


--
-- Name: products products_slug_key601; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key601 UNIQUE (slug);


--
-- Name: products products_slug_key602; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key602 UNIQUE (slug);


--
-- Name: products products_slug_key603; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key603 UNIQUE (slug);


--
-- Name: products products_slug_key604; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key604 UNIQUE (slug);


--
-- Name: products products_slug_key605; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key605 UNIQUE (slug);


--
-- Name: products products_slug_key606; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key606 UNIQUE (slug);


--
-- Name: products products_slug_key607; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key607 UNIQUE (slug);


--
-- Name: products products_slug_key608; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key608 UNIQUE (slug);


--
-- Name: products products_slug_key609; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key609 UNIQUE (slug);


--
-- Name: products products_slug_key61; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key61 UNIQUE (slug);


--
-- Name: products products_slug_key610; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key610 UNIQUE (slug);


--
-- Name: products products_slug_key611; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key611 UNIQUE (slug);


--
-- Name: products products_slug_key612; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key612 UNIQUE (slug);


--
-- Name: products products_slug_key613; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key613 UNIQUE (slug);


--
-- Name: products products_slug_key614; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key614 UNIQUE (slug);


--
-- Name: products products_slug_key615; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key615 UNIQUE (slug);


--
-- Name: products products_slug_key616; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key616 UNIQUE (slug);


--
-- Name: products products_slug_key617; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key617 UNIQUE (slug);


--
-- Name: products products_slug_key618; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key618 UNIQUE (slug);


--
-- Name: products products_slug_key619; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key619 UNIQUE (slug);


--
-- Name: products products_slug_key62; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key62 UNIQUE (slug);


--
-- Name: products products_slug_key620; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key620 UNIQUE (slug);


--
-- Name: products products_slug_key621; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key621 UNIQUE (slug);


--
-- Name: products products_slug_key622; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key622 UNIQUE (slug);


--
-- Name: products products_slug_key623; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key623 UNIQUE (slug);


--
-- Name: products products_slug_key624; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key624 UNIQUE (slug);


--
-- Name: products products_slug_key625; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key625 UNIQUE (slug);


--
-- Name: products products_slug_key626; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key626 UNIQUE (slug);


--
-- Name: products products_slug_key627; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key627 UNIQUE (slug);


--
-- Name: products products_slug_key628; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key628 UNIQUE (slug);


--
-- Name: products products_slug_key629; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key629 UNIQUE (slug);


--
-- Name: products products_slug_key63; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key63 UNIQUE (slug);


--
-- Name: products products_slug_key630; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key630 UNIQUE (slug);


--
-- Name: products products_slug_key631; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key631 UNIQUE (slug);


--
-- Name: products products_slug_key632; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key632 UNIQUE (slug);


--
-- Name: products products_slug_key633; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key633 UNIQUE (slug);


--
-- Name: products products_slug_key634; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key634 UNIQUE (slug);


--
-- Name: products products_slug_key635; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key635 UNIQUE (slug);


--
-- Name: products products_slug_key636; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key636 UNIQUE (slug);


--
-- Name: products products_slug_key637; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key637 UNIQUE (slug);


--
-- Name: products products_slug_key64; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key64 UNIQUE (slug);


--
-- Name: products products_slug_key65; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key65 UNIQUE (slug);


--
-- Name: products products_slug_key66; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key66 UNIQUE (slug);


--
-- Name: products products_slug_key67; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key67 UNIQUE (slug);


--
-- Name: products products_slug_key68; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key68 UNIQUE (slug);


--
-- Name: products products_slug_key69; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key69 UNIQUE (slug);


--
-- Name: products products_slug_key7; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key7 UNIQUE (slug);


--
-- Name: products products_slug_key70; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key70 UNIQUE (slug);


--
-- Name: products products_slug_key71; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key71 UNIQUE (slug);


--
-- Name: products products_slug_key72; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key72 UNIQUE (slug);


--
-- Name: products products_slug_key73; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key73 UNIQUE (slug);


--
-- Name: products products_slug_key74; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key74 UNIQUE (slug);


--
-- Name: products products_slug_key75; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key75 UNIQUE (slug);


--
-- Name: products products_slug_key76; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key76 UNIQUE (slug);


--
-- Name: products products_slug_key77; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key77 UNIQUE (slug);


--
-- Name: products products_slug_key78; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key78 UNIQUE (slug);


--
-- Name: products products_slug_key79; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key79 UNIQUE (slug);


--
-- Name: products products_slug_key8; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key8 UNIQUE (slug);


--
-- Name: products products_slug_key80; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key80 UNIQUE (slug);


--
-- Name: products products_slug_key81; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key81 UNIQUE (slug);


--
-- Name: products products_slug_key82; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key82 UNIQUE (slug);


--
-- Name: products products_slug_key83; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key83 UNIQUE (slug);


--
-- Name: products products_slug_key84; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key84 UNIQUE (slug);


--
-- Name: products products_slug_key85; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key85 UNIQUE (slug);


--
-- Name: products products_slug_key86; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key86 UNIQUE (slug);


--
-- Name: products products_slug_key87; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key87 UNIQUE (slug);


--
-- Name: products products_slug_key88; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key88 UNIQUE (slug);


--
-- Name: products products_slug_key89; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key89 UNIQUE (slug);


--
-- Name: products products_slug_key9; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key9 UNIQUE (slug);


--
-- Name: products products_slug_key90; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key90 UNIQUE (slug);


--
-- Name: products products_slug_key91; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key91 UNIQUE (slug);


--
-- Name: products products_slug_key92; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key92 UNIQUE (slug);


--
-- Name: products products_slug_key93; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key93 UNIQUE (slug);


--
-- Name: products products_slug_key94; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key94 UNIQUE (slug);


--
-- Name: products products_slug_key95; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key95 UNIQUE (slug);


--
-- Name: products products_slug_key96; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key96 UNIQUE (slug);


--
-- Name: products products_slug_key97; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key97 UNIQUE (slug);


--
-- Name: products products_slug_key98; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key98 UNIQUE (slug);


--
-- Name: products products_slug_key99; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key99 UNIQUE (slug);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_token_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key1; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key1 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key10; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key10 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key100; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key100 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key101; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key101 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key102; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key102 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key103; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key103 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key104; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key104 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key105; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key105 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key106; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key106 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key107; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key107 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key108; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key108 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key109; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key109 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key11; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key11 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key110; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key110 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key111; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key111 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key112; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key112 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key113; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key113 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key114; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key114 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key115; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key115 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key116; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key116 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key117; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key117 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key118; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key118 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key119; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key119 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key12; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key12 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key120; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key120 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key121; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key121 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key122; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key122 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key123; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key123 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key124; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key124 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key125; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key125 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key126; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key126 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key127; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key127 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key128; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key128 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key129; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key129 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key13; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key13 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key130; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key130 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key131; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key131 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key132; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key132 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key133; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key133 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key134; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key134 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key135; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key135 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key136; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key136 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key137; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key137 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key138; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key138 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key139; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key139 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key14; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key14 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key140; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key140 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key141; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key141 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key142; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key142 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key143; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key143 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key144; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key144 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key145; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key145 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key146; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key146 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key147; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key147 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key148; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key148 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key149; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key149 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key15; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key15 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key150; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key150 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key151; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key151 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key152; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key152 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key153; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key153 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key154; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key154 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key155; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key155 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key156; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key156 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key157; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key157 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key158; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key158 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key159; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key159 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key16; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key16 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key160; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key160 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key161; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key161 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key162; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key162 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key163; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key163 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key164; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key164 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key165; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key165 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key166; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key166 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key167; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key167 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key168; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key168 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key169; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key169 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key17; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key17 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key170; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key170 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key171; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key171 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key172; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key172 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key173; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key173 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key174; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key174 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key175; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key175 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key176; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key176 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key177; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key177 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key178; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key178 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key179; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key179 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key18; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key18 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key180; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key180 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key181; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key181 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key182; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key182 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key183; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key183 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key184; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key184 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key185; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key185 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key186; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key186 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key187; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key187 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key188; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key188 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key189; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key189 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key19; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key19 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key190; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key190 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key191; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key191 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key192; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key192 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key193; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key193 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key194; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key194 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key195; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key195 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key196; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key196 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key197; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key197 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key198; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key198 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key199; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key199 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key2 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key20; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key20 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key200; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key200 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key201; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key201 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key202; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key202 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key203; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key203 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key204; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key204 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key205; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key205 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key206; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key206 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key207; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key207 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key208; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key208 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key209; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key209 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key21; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key21 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key210; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key210 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key211; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key211 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key212; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key212 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key213; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key213 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key214; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key214 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key215; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key215 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key216; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key216 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key217; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key217 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key218; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key218 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key219; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key219 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key22; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key22 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key220; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key220 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key221; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key221 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key222; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key222 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key223; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key223 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key224; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key224 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key225; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key225 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key226; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key226 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key227; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key227 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key228; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key228 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key229; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key229 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key23; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key23 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key230; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key230 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key231; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key231 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key232; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key232 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key233; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key233 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key234; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key234 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key235; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key235 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key236; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key236 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key237; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key237 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key238; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key238 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key239; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key239 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key24; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key24 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key240; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key240 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key241; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key241 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key242; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key242 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key243; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key243 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key244; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key244 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key245; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key245 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key246; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key246 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key247; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key247 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key248; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key248 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key249; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key249 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key25; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key25 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key250; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key250 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key251; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key251 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key252; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key252 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key253; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key253 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key254; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key254 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key255; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key255 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key256; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key256 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key257; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key257 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key258; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key258 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key259; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key259 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key26; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key26 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key260; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key260 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key261; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key261 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key262; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key262 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key263; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key263 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key264; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key264 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key265; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key265 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key266; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key266 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key267; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key267 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key268; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key268 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key269; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key269 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key27; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key27 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key270; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key270 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key271; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key271 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key272; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key272 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key273; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key273 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key274; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key274 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key275; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key275 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key276; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key276 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key277; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key277 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key278; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key278 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key279; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key279 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key28; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key28 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key280; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key280 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key281; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key281 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key282; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key282 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key283; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key283 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key284; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key284 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key285; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key285 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key286; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key286 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key287; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key287 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key288; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key288 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key289; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key289 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key29; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key29 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key290; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key290 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key291; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key291 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key292; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key292 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key293; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key293 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key294; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key294 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key295; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key295 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key296; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key296 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key297; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key297 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key298; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key298 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key299; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key299 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key3; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key3 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key30; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key30 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key300; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key300 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key301; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key301 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key302; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key302 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key303; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key303 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key304; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key304 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key305; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key305 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key306; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key306 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key307; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key307 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key308; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key308 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key309; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key309 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key31; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key31 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key310; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key310 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key311; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key311 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key312; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key312 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key313; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key313 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key314; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key314 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key315; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key315 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key316; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key316 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key317; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key317 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key318; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key318 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key319; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key319 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key32; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key32 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key320; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key320 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key321; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key321 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key322; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key322 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key323; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key323 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key324; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key324 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key325; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key325 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key326; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key326 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key327; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key327 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key328; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key328 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key329; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key329 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key33; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key33 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key330; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key330 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key331; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key331 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key332; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key332 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key333; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key333 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key334; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key334 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key335; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key335 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key336; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key336 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key337; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key337 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key338; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key338 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key339; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key339 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key34; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key34 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key340; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key340 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key341; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key341 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key342; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key342 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key343; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key343 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key344; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key344 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key345; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key345 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key346; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key346 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key347; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key347 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key348; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key348 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key349; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key349 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key35; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key35 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key350; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key350 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key351; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key351 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key352; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key352 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key353; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key353 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key354; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key354 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key355; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key355 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key356; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key356 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key357; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key357 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key358; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key358 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key359; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key359 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key36; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key36 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key360; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key360 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key361; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key361 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key362; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key362 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key363; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key363 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key364; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key364 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key365; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key365 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key366; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key366 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key367; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key367 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key368; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key368 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key369; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key369 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key37; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key37 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key370; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key370 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key371; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key371 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key372; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key372 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key373; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key373 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key374; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key374 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key375; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key375 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key376; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key376 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key377; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key377 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key378; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key378 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key379; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key379 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key38; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key38 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key380; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key380 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key381; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key381 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key382; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key382 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key383; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key383 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key384; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key384 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key385; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key385 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key386; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key386 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key387; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key387 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key388; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key388 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key389; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key389 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key39; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key39 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key390; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key390 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key391; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key391 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key392; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key392 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key393; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key393 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key394; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key394 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key395; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key395 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key396; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key396 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key397; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key397 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key398; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key398 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key399; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key399 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key4; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key4 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key40; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key40 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key400; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key400 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key401; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key401 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key402; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key402 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key403; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key403 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key404; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key404 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key405; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key405 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key406; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key406 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key407; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key407 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key408; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key408 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key409; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key409 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key41; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key41 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key410; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key410 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key411; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key411 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key412; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key412 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key413; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key413 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key414; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key414 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key415; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key415 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key416; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key416 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key417; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key417 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key418; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key418 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key419; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key419 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key42; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key42 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key420; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key420 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key421; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key421 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key422; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key422 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key423; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key423 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key424; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key424 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key425; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key425 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key426; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key426 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key427; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key427 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key428; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key428 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key429; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key429 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key43; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key43 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key430; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key430 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key431; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key431 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key432; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key432 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key433; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key433 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key434; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key434 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key435; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key435 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key436; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key436 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key437; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key437 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key438; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key438 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key439; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key439 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key44; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key44 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key440; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key440 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key441; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key441 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key442; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key442 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key443; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key443 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key444; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key444 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key445; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key445 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key446; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key446 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key447; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key447 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key448; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key448 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key449; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key449 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key45; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key45 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key450; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key450 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key451; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key451 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key452; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key452 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key453; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key453 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key454; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key454 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key455; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key455 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key456; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key456 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key457; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key457 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key458; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key458 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key459; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key459 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key46; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key46 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key460; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key460 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key461; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key461 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key462; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key462 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key463; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key463 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key464; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key464 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key465; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key465 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key466; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key466 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key467; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key467 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key468; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key468 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key469; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key469 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key47; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key47 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key470; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key470 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key471; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key471 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key472; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key472 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key473; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key473 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key474; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key474 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key475; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key475 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key476; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key476 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key477; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key477 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key478; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key478 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key479; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key479 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key48; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key48 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key480; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key480 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key481; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key481 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key482; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key482 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key483; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key483 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key484; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key484 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key485; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key485 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key486; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key486 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key487; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key487 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key488; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key488 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key489; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key489 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key49; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key49 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key490; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key490 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key491; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key491 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key492; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key492 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key493; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key493 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key494; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key494 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key495; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key495 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key496; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key496 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key497; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key497 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key498; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key498 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key499; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key499 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key5; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key5 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key50; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key50 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key500; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key500 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key501; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key501 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key502; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key502 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key503; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key503 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key504; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key504 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key505; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key505 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key506; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key506 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key507; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key507 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key508; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key508 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key509; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key509 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key51; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key51 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key510; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key510 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key511; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key511 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key512; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key512 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key513; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key513 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key514; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key514 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key515; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key515 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key516; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key516 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key517; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key517 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key518; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key518 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key519; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key519 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key52; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key52 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key520; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key520 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key521; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key521 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key522; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key522 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key523; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key523 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key524; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key524 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key525; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key525 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key526; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key526 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key527; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key527 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key528; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key528 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key529; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key529 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key53; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key53 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key530; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key530 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key531; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key531 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key532; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key532 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key533; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key533 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key534; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key534 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key535; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key535 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key536; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key536 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key537; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key537 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key538; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key538 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key539; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key539 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key54; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key54 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key540; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key540 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key541; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key541 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key542; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key542 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key543; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key543 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key544; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key544 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key545; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key545 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key546; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key546 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key547; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key547 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key548; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key548 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key549; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key549 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key55; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key55 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key550; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key550 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key551; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key551 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key552; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key552 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key553; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key553 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key554; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key554 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key555; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key555 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key556; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key556 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key557; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key557 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key558; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key558 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key559; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key559 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key56; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key56 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key560; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key560 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key561; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key561 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key562; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key562 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key563; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key563 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key564; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key564 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key565; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key565 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key566; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key566 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key567; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key567 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key568; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key568 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key569; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key569 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key57; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key57 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key570; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key570 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key571; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key571 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key572; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key572 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key573; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key573 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key574; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key574 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key575; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key575 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key576; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key576 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key577; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key577 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key578; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key578 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key579; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key579 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key58; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key58 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key580; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key580 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key581; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key581 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key582; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key582 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key583; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key583 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key584; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key584 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key585; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key585 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key586; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key586 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key587; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key587 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key588; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key588 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key589; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key589 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key59; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key59 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key590; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key590 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key591; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key591 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key592; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key592 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key593; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key593 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key594; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key594 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key595; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key595 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key596; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key596 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key597; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key597 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key598; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key598 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key599; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key599 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key6 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key60; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key60 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key600; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key600 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key601; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key601 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key602; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key602 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key603; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key603 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key604; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key604 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key605; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key605 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key606; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key606 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key607; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key607 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key608; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key608 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key609; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key609 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key61; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key61 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key610; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key610 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key611; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key611 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key612; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key612 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key613; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key613 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key614; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key614 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key615; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key615 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key616; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key616 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key617; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key617 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key618; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key618 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key619; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key619 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key62; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key62 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key620; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key620 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key621; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key621 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key622; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key622 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key623; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key623 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key624; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key624 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key625; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key625 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key626; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key626 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key627; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key627 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key628; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key628 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key629; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key629 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key63; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key63 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key630; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key630 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key631; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key631 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key632; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key632 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key633; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key633 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key634; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key634 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key635; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key635 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key636; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key636 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key637; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key637 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key638; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key638 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key639; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key639 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key64; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key64 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key640; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key640 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key641; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key641 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key642; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key642 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key643; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key643 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key644; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key644 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key645; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key645 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key646; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key646 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key647; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key647 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key648; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key648 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key649; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key649 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key65; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key65 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key650; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key650 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key651; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key651 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key652; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key652 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key653; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key653 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key654; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key654 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key655; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key655 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key656; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key656 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key657; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key657 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key658; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key658 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key659; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key659 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key66; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key66 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key660; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key660 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key661; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key661 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key662; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key662 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key663; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key663 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key664; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key664 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key665; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key665 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key666; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key666 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key667; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key667 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key668; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key668 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key669; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key669 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key67; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key67 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key670; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key670 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key671; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key671 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key672; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key672 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key673; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key673 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key674; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key674 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key675; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key675 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key676; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key676 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key677; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key677 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key678; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key678 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key679; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key679 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key68; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key68 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key680; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key680 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key681; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key681 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key682; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key682 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key683; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key683 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key684; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key684 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key685; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key685 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key686; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key686 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key687; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key687 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key688; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key688 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key689; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key689 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key69; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key69 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key690; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key690 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key691; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key691 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key692; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key692 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key693; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key693 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key694; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key694 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key695; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key695 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key696; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key696 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key697; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key697 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key698; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key698 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key699; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key699 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key7; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key7 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key70; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key70 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key700; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key700 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key701; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key701 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key702; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key702 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key703; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key703 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key704; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key704 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key705; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key705 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key706; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key706 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key707; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key707 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key708; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key708 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key709; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key709 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key71; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key71 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key710; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key710 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key711; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key711 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key712; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key712 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key713; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key713 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key714; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key714 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key715; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key715 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key716; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key716 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key717; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key717 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key718; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key718 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key719; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key719 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key72; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key72 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key720; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key720 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key721; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key721 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key722; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key722 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key723; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key723 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key724; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key724 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key725; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key725 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key726; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key726 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key727; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key727 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key728; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key728 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key729; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key729 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key73; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key73 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key730; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key730 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key731; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key731 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key732; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key732 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key733; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key733 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key734; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key734 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key735; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key735 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key736; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key736 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key737; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key737 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key738; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key738 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key739; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key739 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key74; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key74 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key740; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key740 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key741; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key741 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key742; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key742 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key743; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key743 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key744; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key744 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key745; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key745 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key746; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key746 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key747; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key747 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key748; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key748 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key749; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key749 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key75; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key75 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key750; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key750 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key751; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key751 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key752; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key752 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key753; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key753 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key754; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key754 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key755; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key755 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key756; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key756 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key757; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key757 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key758; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key758 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key759; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key759 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key76; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key76 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key760; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key760 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key761; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key761 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key762; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key762 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key763; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key763 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key764; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key764 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key765; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key765 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key766; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key766 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key767; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key767 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key768; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key768 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key769; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key769 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key77; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key77 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key770; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key770 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key771; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key771 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key772; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key772 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key773; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key773 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key774; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key774 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key775; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key775 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key776; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key776 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key777; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key777 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key778; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key778 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key779; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key779 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key78; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key78 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key780; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key780 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key781; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key781 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key782; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key782 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key783; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key783 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key784; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key784 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key785; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key785 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key786; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key786 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key787; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key787 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key788; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key788 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key789; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key789 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key79; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key79 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key790; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key790 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key791; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key791 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key792; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key792 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key793; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key793 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key794; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key794 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key795; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key795 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key796; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key796 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key797; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key797 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key798; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key798 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key799; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key799 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key8; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key8 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key80; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key80 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key800; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key800 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key801; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key801 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key802; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key802 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key803; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key803 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key804; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key804 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key805; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key805 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key806; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key806 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key807; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key807 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key808; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key808 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key809; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key809 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key81; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key81 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key82; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key82 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key83; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key83 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key84; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key84 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key85; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key85 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key86; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key86 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key87; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key87 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key88; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key88 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key89; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key89 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key9; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key9 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key90; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key90 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key91; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key91 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key92; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key92 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key93; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key93 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key94; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key94 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key95; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key95 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key96; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key96 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key97; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key97 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key98; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key98 UNIQUE (token);


--
-- Name: refresh_tokens refresh_tokens_token_key99; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key99 UNIQUE (token);


--
-- Name: refunds refunds_operation_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key1; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key1 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key10; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key10 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key11; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key11 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key12; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key12 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key13; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key13 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key14; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key14 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key15; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key15 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key2 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key3; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key3 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key4; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key4 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key5; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key5 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key6 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key7; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key7 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key8; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key8 UNIQUE (operation_key);


--
-- Name: refunds refunds_operation_key_key9; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_operation_key_key9 UNIQUE (operation_key);


--
-- Name: refunds refunds_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_pkey PRIMARY KEY (id);


--
-- Name: refunds refunds_razorpay_refund_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key1; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key1 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key10; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key10 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key11; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key11 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key12; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key12 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key13; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key13 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key14; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key14 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key15; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key15 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key2 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key3; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key3 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key4; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key4 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key5; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key5 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key6 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key7; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key7 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key8; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key8 UNIQUE (razorpay_refund_id);


--
-- Name: refunds refunds_razorpay_refund_id_key9; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_razorpay_refund_id_key9 UNIQUE (razorpay_refund_id);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: users users_phone_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key UNIQUE (phone);


--
-- Name: users users_phone_key1; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key1 UNIQUE (phone);


--
-- Name: users users_phone_key10; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key10 UNIQUE (phone);


--
-- Name: users users_phone_key100; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key100 UNIQUE (phone);


--
-- Name: users users_phone_key101; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key101 UNIQUE (phone);


--
-- Name: users users_phone_key102; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key102 UNIQUE (phone);


--
-- Name: users users_phone_key103; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key103 UNIQUE (phone);


--
-- Name: users users_phone_key104; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key104 UNIQUE (phone);


--
-- Name: users users_phone_key105; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key105 UNIQUE (phone);


--
-- Name: users users_phone_key106; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key106 UNIQUE (phone);


--
-- Name: users users_phone_key107; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key107 UNIQUE (phone);


--
-- Name: users users_phone_key108; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key108 UNIQUE (phone);


--
-- Name: users users_phone_key109; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key109 UNIQUE (phone);


--
-- Name: users users_phone_key11; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key11 UNIQUE (phone);


--
-- Name: users users_phone_key110; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key110 UNIQUE (phone);


--
-- Name: users users_phone_key111; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key111 UNIQUE (phone);


--
-- Name: users users_phone_key112; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key112 UNIQUE (phone);


--
-- Name: users users_phone_key113; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key113 UNIQUE (phone);


--
-- Name: users users_phone_key114; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key114 UNIQUE (phone);


--
-- Name: users users_phone_key115; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key115 UNIQUE (phone);


--
-- Name: users users_phone_key116; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key116 UNIQUE (phone);


--
-- Name: users users_phone_key117; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key117 UNIQUE (phone);


--
-- Name: users users_phone_key118; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key118 UNIQUE (phone);


--
-- Name: users users_phone_key119; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key119 UNIQUE (phone);


--
-- Name: users users_phone_key12; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key12 UNIQUE (phone);


--
-- Name: users users_phone_key120; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key120 UNIQUE (phone);


--
-- Name: users users_phone_key121; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key121 UNIQUE (phone);


--
-- Name: users users_phone_key122; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key122 UNIQUE (phone);


--
-- Name: users users_phone_key123; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key123 UNIQUE (phone);


--
-- Name: users users_phone_key124; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key124 UNIQUE (phone);


--
-- Name: users users_phone_key125; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key125 UNIQUE (phone);


--
-- Name: users users_phone_key126; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key126 UNIQUE (phone);


--
-- Name: users users_phone_key127; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key127 UNIQUE (phone);


--
-- Name: users users_phone_key128; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key128 UNIQUE (phone);


--
-- Name: users users_phone_key129; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key129 UNIQUE (phone);


--
-- Name: users users_phone_key13; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key13 UNIQUE (phone);


--
-- Name: users users_phone_key130; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key130 UNIQUE (phone);


--
-- Name: users users_phone_key131; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key131 UNIQUE (phone);


--
-- Name: users users_phone_key132; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key132 UNIQUE (phone);


--
-- Name: users users_phone_key133; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key133 UNIQUE (phone);


--
-- Name: users users_phone_key134; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key134 UNIQUE (phone);


--
-- Name: users users_phone_key135; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key135 UNIQUE (phone);


--
-- Name: users users_phone_key136; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key136 UNIQUE (phone);


--
-- Name: users users_phone_key137; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key137 UNIQUE (phone);


--
-- Name: users users_phone_key138; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key138 UNIQUE (phone);


--
-- Name: users users_phone_key139; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key139 UNIQUE (phone);


--
-- Name: users users_phone_key14; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key14 UNIQUE (phone);


--
-- Name: users users_phone_key140; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key140 UNIQUE (phone);


--
-- Name: users users_phone_key141; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key141 UNIQUE (phone);


--
-- Name: users users_phone_key142; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key142 UNIQUE (phone);


--
-- Name: users users_phone_key143; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key143 UNIQUE (phone);


--
-- Name: users users_phone_key144; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key144 UNIQUE (phone);


--
-- Name: users users_phone_key145; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key145 UNIQUE (phone);


--
-- Name: users users_phone_key146; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key146 UNIQUE (phone);


--
-- Name: users users_phone_key147; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key147 UNIQUE (phone);


--
-- Name: users users_phone_key148; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key148 UNIQUE (phone);


--
-- Name: users users_phone_key149; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key149 UNIQUE (phone);


--
-- Name: users users_phone_key15; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key15 UNIQUE (phone);


--
-- Name: users users_phone_key150; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key150 UNIQUE (phone);


--
-- Name: users users_phone_key151; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key151 UNIQUE (phone);


--
-- Name: users users_phone_key152; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key152 UNIQUE (phone);


--
-- Name: users users_phone_key153; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key153 UNIQUE (phone);


--
-- Name: users users_phone_key154; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key154 UNIQUE (phone);


--
-- Name: users users_phone_key155; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key155 UNIQUE (phone);


--
-- Name: users users_phone_key156; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key156 UNIQUE (phone);


--
-- Name: users users_phone_key157; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key157 UNIQUE (phone);


--
-- Name: users users_phone_key158; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key158 UNIQUE (phone);


--
-- Name: users users_phone_key159; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key159 UNIQUE (phone);


--
-- Name: users users_phone_key16; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key16 UNIQUE (phone);


--
-- Name: users users_phone_key160; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key160 UNIQUE (phone);


--
-- Name: users users_phone_key161; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key161 UNIQUE (phone);


--
-- Name: users users_phone_key162; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key162 UNIQUE (phone);


--
-- Name: users users_phone_key163; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key163 UNIQUE (phone);


--
-- Name: users users_phone_key164; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key164 UNIQUE (phone);


--
-- Name: users users_phone_key165; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key165 UNIQUE (phone);


--
-- Name: users users_phone_key166; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key166 UNIQUE (phone);


--
-- Name: users users_phone_key167; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key167 UNIQUE (phone);


--
-- Name: users users_phone_key168; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key168 UNIQUE (phone);


--
-- Name: users users_phone_key169; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key169 UNIQUE (phone);


--
-- Name: users users_phone_key17; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key17 UNIQUE (phone);


--
-- Name: users users_phone_key170; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key170 UNIQUE (phone);


--
-- Name: users users_phone_key171; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key171 UNIQUE (phone);


--
-- Name: users users_phone_key172; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key172 UNIQUE (phone);


--
-- Name: users users_phone_key173; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key173 UNIQUE (phone);


--
-- Name: users users_phone_key174; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key174 UNIQUE (phone);


--
-- Name: users users_phone_key175; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key175 UNIQUE (phone);


--
-- Name: users users_phone_key176; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key176 UNIQUE (phone);


--
-- Name: users users_phone_key177; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key177 UNIQUE (phone);


--
-- Name: users users_phone_key178; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key178 UNIQUE (phone);


--
-- Name: users users_phone_key179; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key179 UNIQUE (phone);


--
-- Name: users users_phone_key18; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key18 UNIQUE (phone);


--
-- Name: users users_phone_key180; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key180 UNIQUE (phone);


--
-- Name: users users_phone_key181; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key181 UNIQUE (phone);


--
-- Name: users users_phone_key182; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key182 UNIQUE (phone);


--
-- Name: users users_phone_key183; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key183 UNIQUE (phone);


--
-- Name: users users_phone_key184; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key184 UNIQUE (phone);


--
-- Name: users users_phone_key185; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key185 UNIQUE (phone);


--
-- Name: users users_phone_key186; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key186 UNIQUE (phone);


--
-- Name: users users_phone_key187; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key187 UNIQUE (phone);


--
-- Name: users users_phone_key188; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key188 UNIQUE (phone);


--
-- Name: users users_phone_key189; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key189 UNIQUE (phone);


--
-- Name: users users_phone_key19; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key19 UNIQUE (phone);


--
-- Name: users users_phone_key190; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key190 UNIQUE (phone);


--
-- Name: users users_phone_key191; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key191 UNIQUE (phone);


--
-- Name: users users_phone_key192; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key192 UNIQUE (phone);


--
-- Name: users users_phone_key193; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key193 UNIQUE (phone);


--
-- Name: users users_phone_key194; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key194 UNIQUE (phone);


--
-- Name: users users_phone_key195; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key195 UNIQUE (phone);


--
-- Name: users users_phone_key196; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key196 UNIQUE (phone);


--
-- Name: users users_phone_key197; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key197 UNIQUE (phone);


--
-- Name: users users_phone_key198; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key198 UNIQUE (phone);


--
-- Name: users users_phone_key199; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key199 UNIQUE (phone);


--
-- Name: users users_phone_key2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key2 UNIQUE (phone);


--
-- Name: users users_phone_key20; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key20 UNIQUE (phone);


--
-- Name: users users_phone_key200; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key200 UNIQUE (phone);


--
-- Name: users users_phone_key201; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key201 UNIQUE (phone);


--
-- Name: users users_phone_key202; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key202 UNIQUE (phone);


--
-- Name: users users_phone_key203; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key203 UNIQUE (phone);


--
-- Name: users users_phone_key204; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key204 UNIQUE (phone);


--
-- Name: users users_phone_key205; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key205 UNIQUE (phone);


--
-- Name: users users_phone_key206; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key206 UNIQUE (phone);


--
-- Name: users users_phone_key207; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key207 UNIQUE (phone);


--
-- Name: users users_phone_key208; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key208 UNIQUE (phone);


--
-- Name: users users_phone_key209; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key209 UNIQUE (phone);


--
-- Name: users users_phone_key21; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key21 UNIQUE (phone);


--
-- Name: users users_phone_key210; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key210 UNIQUE (phone);


--
-- Name: users users_phone_key211; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key211 UNIQUE (phone);


--
-- Name: users users_phone_key212; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key212 UNIQUE (phone);


--
-- Name: users users_phone_key213; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key213 UNIQUE (phone);


--
-- Name: users users_phone_key214; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key214 UNIQUE (phone);


--
-- Name: users users_phone_key215; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key215 UNIQUE (phone);


--
-- Name: users users_phone_key216; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key216 UNIQUE (phone);


--
-- Name: users users_phone_key217; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key217 UNIQUE (phone);


--
-- Name: users users_phone_key218; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key218 UNIQUE (phone);


--
-- Name: users users_phone_key219; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key219 UNIQUE (phone);


--
-- Name: users users_phone_key22; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key22 UNIQUE (phone);


--
-- Name: users users_phone_key220; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key220 UNIQUE (phone);


--
-- Name: users users_phone_key221; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key221 UNIQUE (phone);


--
-- Name: users users_phone_key222; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key222 UNIQUE (phone);


--
-- Name: users users_phone_key223; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key223 UNIQUE (phone);


--
-- Name: users users_phone_key224; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key224 UNIQUE (phone);


--
-- Name: users users_phone_key225; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key225 UNIQUE (phone);


--
-- Name: users users_phone_key226; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key226 UNIQUE (phone);


--
-- Name: users users_phone_key227; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key227 UNIQUE (phone);


--
-- Name: users users_phone_key228; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key228 UNIQUE (phone);


--
-- Name: users users_phone_key229; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key229 UNIQUE (phone);


--
-- Name: users users_phone_key23; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key23 UNIQUE (phone);


--
-- Name: users users_phone_key230; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key230 UNIQUE (phone);


--
-- Name: users users_phone_key231; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key231 UNIQUE (phone);


--
-- Name: users users_phone_key232; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key232 UNIQUE (phone);


--
-- Name: users users_phone_key233; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key233 UNIQUE (phone);


--
-- Name: users users_phone_key234; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key234 UNIQUE (phone);


--
-- Name: users users_phone_key235; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key235 UNIQUE (phone);


--
-- Name: users users_phone_key236; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key236 UNIQUE (phone);


--
-- Name: users users_phone_key237; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key237 UNIQUE (phone);


--
-- Name: users users_phone_key238; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key238 UNIQUE (phone);


--
-- Name: users users_phone_key239; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key239 UNIQUE (phone);


--
-- Name: users users_phone_key24; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key24 UNIQUE (phone);


--
-- Name: users users_phone_key240; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key240 UNIQUE (phone);


--
-- Name: users users_phone_key241; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key241 UNIQUE (phone);


--
-- Name: users users_phone_key242; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key242 UNIQUE (phone);


--
-- Name: users users_phone_key243; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key243 UNIQUE (phone);


--
-- Name: users users_phone_key244; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key244 UNIQUE (phone);


--
-- Name: users users_phone_key245; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key245 UNIQUE (phone);


--
-- Name: users users_phone_key246; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key246 UNIQUE (phone);


--
-- Name: users users_phone_key247; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key247 UNIQUE (phone);


--
-- Name: users users_phone_key248; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key248 UNIQUE (phone);


--
-- Name: users users_phone_key249; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key249 UNIQUE (phone);


--
-- Name: users users_phone_key25; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key25 UNIQUE (phone);


--
-- Name: users users_phone_key250; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key250 UNIQUE (phone);


--
-- Name: users users_phone_key251; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key251 UNIQUE (phone);


--
-- Name: users users_phone_key252; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key252 UNIQUE (phone);


--
-- Name: users users_phone_key253; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key253 UNIQUE (phone);


--
-- Name: users users_phone_key254; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key254 UNIQUE (phone);


--
-- Name: users users_phone_key255; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key255 UNIQUE (phone);


--
-- Name: users users_phone_key256; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key256 UNIQUE (phone);


--
-- Name: users users_phone_key257; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key257 UNIQUE (phone);


--
-- Name: users users_phone_key258; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key258 UNIQUE (phone);


--
-- Name: users users_phone_key259; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key259 UNIQUE (phone);


--
-- Name: users users_phone_key26; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key26 UNIQUE (phone);


--
-- Name: users users_phone_key260; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key260 UNIQUE (phone);


--
-- Name: users users_phone_key261; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key261 UNIQUE (phone);


--
-- Name: users users_phone_key262; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key262 UNIQUE (phone);


--
-- Name: users users_phone_key263; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key263 UNIQUE (phone);


--
-- Name: users users_phone_key264; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key264 UNIQUE (phone);


--
-- Name: users users_phone_key265; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key265 UNIQUE (phone);


--
-- Name: users users_phone_key266; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key266 UNIQUE (phone);


--
-- Name: users users_phone_key267; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key267 UNIQUE (phone);


--
-- Name: users users_phone_key268; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key268 UNIQUE (phone);


--
-- Name: users users_phone_key269; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key269 UNIQUE (phone);


--
-- Name: users users_phone_key27; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key27 UNIQUE (phone);


--
-- Name: users users_phone_key270; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key270 UNIQUE (phone);


--
-- Name: users users_phone_key271; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key271 UNIQUE (phone);


--
-- Name: users users_phone_key272; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key272 UNIQUE (phone);


--
-- Name: users users_phone_key273; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key273 UNIQUE (phone);


--
-- Name: users users_phone_key274; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key274 UNIQUE (phone);


--
-- Name: users users_phone_key275; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key275 UNIQUE (phone);


--
-- Name: users users_phone_key276; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key276 UNIQUE (phone);


--
-- Name: users users_phone_key277; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key277 UNIQUE (phone);


--
-- Name: users users_phone_key278; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key278 UNIQUE (phone);


--
-- Name: users users_phone_key279; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key279 UNIQUE (phone);


--
-- Name: users users_phone_key28; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key28 UNIQUE (phone);


--
-- Name: users users_phone_key280; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key280 UNIQUE (phone);


--
-- Name: users users_phone_key281; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key281 UNIQUE (phone);


--
-- Name: users users_phone_key282; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key282 UNIQUE (phone);


--
-- Name: users users_phone_key283; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key283 UNIQUE (phone);


--
-- Name: users users_phone_key284; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key284 UNIQUE (phone);


--
-- Name: users users_phone_key285; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key285 UNIQUE (phone);


--
-- Name: users users_phone_key286; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key286 UNIQUE (phone);


--
-- Name: users users_phone_key287; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key287 UNIQUE (phone);


--
-- Name: users users_phone_key288; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key288 UNIQUE (phone);


--
-- Name: users users_phone_key289; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key289 UNIQUE (phone);


--
-- Name: users users_phone_key29; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key29 UNIQUE (phone);


--
-- Name: users users_phone_key290; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key290 UNIQUE (phone);


--
-- Name: users users_phone_key291; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key291 UNIQUE (phone);


--
-- Name: users users_phone_key292; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key292 UNIQUE (phone);


--
-- Name: users users_phone_key293; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key293 UNIQUE (phone);


--
-- Name: users users_phone_key294; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key294 UNIQUE (phone);


--
-- Name: users users_phone_key295; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key295 UNIQUE (phone);


--
-- Name: users users_phone_key296; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key296 UNIQUE (phone);


--
-- Name: users users_phone_key297; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key297 UNIQUE (phone);


--
-- Name: users users_phone_key298; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key298 UNIQUE (phone);


--
-- Name: users users_phone_key299; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key299 UNIQUE (phone);


--
-- Name: users users_phone_key3; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key3 UNIQUE (phone);


--
-- Name: users users_phone_key30; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key30 UNIQUE (phone);


--
-- Name: users users_phone_key300; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key300 UNIQUE (phone);


--
-- Name: users users_phone_key301; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key301 UNIQUE (phone);


--
-- Name: users users_phone_key302; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key302 UNIQUE (phone);


--
-- Name: users users_phone_key303; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key303 UNIQUE (phone);


--
-- Name: users users_phone_key304; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key304 UNIQUE (phone);


--
-- Name: users users_phone_key305; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key305 UNIQUE (phone);


--
-- Name: users users_phone_key306; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key306 UNIQUE (phone);


--
-- Name: users users_phone_key307; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key307 UNIQUE (phone);


--
-- Name: users users_phone_key308; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key308 UNIQUE (phone);


--
-- Name: users users_phone_key309; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key309 UNIQUE (phone);


--
-- Name: users users_phone_key31; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key31 UNIQUE (phone);


--
-- Name: users users_phone_key310; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key310 UNIQUE (phone);


--
-- Name: users users_phone_key311; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key311 UNIQUE (phone);


--
-- Name: users users_phone_key312; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key312 UNIQUE (phone);


--
-- Name: users users_phone_key313; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key313 UNIQUE (phone);


--
-- Name: users users_phone_key314; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key314 UNIQUE (phone);


--
-- Name: users users_phone_key315; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key315 UNIQUE (phone);


--
-- Name: users users_phone_key316; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key316 UNIQUE (phone);


--
-- Name: users users_phone_key317; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key317 UNIQUE (phone);


--
-- Name: users users_phone_key318; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key318 UNIQUE (phone);


--
-- Name: users users_phone_key319; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key319 UNIQUE (phone);


--
-- Name: users users_phone_key32; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key32 UNIQUE (phone);


--
-- Name: users users_phone_key320; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key320 UNIQUE (phone);


--
-- Name: users users_phone_key321; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key321 UNIQUE (phone);


--
-- Name: users users_phone_key322; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key322 UNIQUE (phone);


--
-- Name: users users_phone_key323; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key323 UNIQUE (phone);


--
-- Name: users users_phone_key324; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key324 UNIQUE (phone);


--
-- Name: users users_phone_key325; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key325 UNIQUE (phone);


--
-- Name: users users_phone_key326; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key326 UNIQUE (phone);


--
-- Name: users users_phone_key327; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key327 UNIQUE (phone);


--
-- Name: users users_phone_key328; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key328 UNIQUE (phone);


--
-- Name: users users_phone_key329; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key329 UNIQUE (phone);


--
-- Name: users users_phone_key33; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key33 UNIQUE (phone);


--
-- Name: users users_phone_key330; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key330 UNIQUE (phone);


--
-- Name: users users_phone_key331; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key331 UNIQUE (phone);


--
-- Name: users users_phone_key332; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key332 UNIQUE (phone);


--
-- Name: users users_phone_key333; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key333 UNIQUE (phone);


--
-- Name: users users_phone_key334; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key334 UNIQUE (phone);


--
-- Name: users users_phone_key335; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key335 UNIQUE (phone);


--
-- Name: users users_phone_key336; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key336 UNIQUE (phone);


--
-- Name: users users_phone_key337; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key337 UNIQUE (phone);


--
-- Name: users users_phone_key338; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key338 UNIQUE (phone);


--
-- Name: users users_phone_key339; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key339 UNIQUE (phone);


--
-- Name: users users_phone_key34; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key34 UNIQUE (phone);


--
-- Name: users users_phone_key340; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key340 UNIQUE (phone);


--
-- Name: users users_phone_key341; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key341 UNIQUE (phone);


--
-- Name: users users_phone_key342; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key342 UNIQUE (phone);


--
-- Name: users users_phone_key343; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key343 UNIQUE (phone);


--
-- Name: users users_phone_key344; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key344 UNIQUE (phone);


--
-- Name: users users_phone_key345; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key345 UNIQUE (phone);


--
-- Name: users users_phone_key346; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key346 UNIQUE (phone);


--
-- Name: users users_phone_key347; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key347 UNIQUE (phone);


--
-- Name: users users_phone_key348; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key348 UNIQUE (phone);


--
-- Name: users users_phone_key349; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key349 UNIQUE (phone);


--
-- Name: users users_phone_key35; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key35 UNIQUE (phone);


--
-- Name: users users_phone_key350; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key350 UNIQUE (phone);


--
-- Name: users users_phone_key351; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key351 UNIQUE (phone);


--
-- Name: users users_phone_key352; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key352 UNIQUE (phone);


--
-- Name: users users_phone_key353; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key353 UNIQUE (phone);


--
-- Name: users users_phone_key354; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key354 UNIQUE (phone);


--
-- Name: users users_phone_key355; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key355 UNIQUE (phone);


--
-- Name: users users_phone_key356; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key356 UNIQUE (phone);


--
-- Name: users users_phone_key357; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key357 UNIQUE (phone);


--
-- Name: users users_phone_key358; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key358 UNIQUE (phone);


--
-- Name: users users_phone_key359; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key359 UNIQUE (phone);


--
-- Name: users users_phone_key36; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key36 UNIQUE (phone);


--
-- Name: users users_phone_key360; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key360 UNIQUE (phone);


--
-- Name: users users_phone_key361; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key361 UNIQUE (phone);


--
-- Name: users users_phone_key362; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key362 UNIQUE (phone);


--
-- Name: users users_phone_key363; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key363 UNIQUE (phone);


--
-- Name: users users_phone_key364; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key364 UNIQUE (phone);


--
-- Name: users users_phone_key365; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key365 UNIQUE (phone);


--
-- Name: users users_phone_key366; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key366 UNIQUE (phone);


--
-- Name: users users_phone_key367; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key367 UNIQUE (phone);


--
-- Name: users users_phone_key368; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key368 UNIQUE (phone);


--
-- Name: users users_phone_key369; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key369 UNIQUE (phone);


--
-- Name: users users_phone_key37; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key37 UNIQUE (phone);


--
-- Name: users users_phone_key370; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key370 UNIQUE (phone);


--
-- Name: users users_phone_key371; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key371 UNIQUE (phone);


--
-- Name: users users_phone_key372; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key372 UNIQUE (phone);


--
-- Name: users users_phone_key373; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key373 UNIQUE (phone);


--
-- Name: users users_phone_key374; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key374 UNIQUE (phone);


--
-- Name: users users_phone_key375; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key375 UNIQUE (phone);


--
-- Name: users users_phone_key376; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key376 UNIQUE (phone);


--
-- Name: users users_phone_key377; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key377 UNIQUE (phone);


--
-- Name: users users_phone_key378; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key378 UNIQUE (phone);


--
-- Name: users users_phone_key379; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key379 UNIQUE (phone);


--
-- Name: users users_phone_key38; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key38 UNIQUE (phone);


--
-- Name: users users_phone_key380; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key380 UNIQUE (phone);


--
-- Name: users users_phone_key381; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key381 UNIQUE (phone);


--
-- Name: users users_phone_key382; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key382 UNIQUE (phone);


--
-- Name: users users_phone_key383; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key383 UNIQUE (phone);


--
-- Name: users users_phone_key384; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key384 UNIQUE (phone);


--
-- Name: users users_phone_key385; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key385 UNIQUE (phone);


--
-- Name: users users_phone_key386; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key386 UNIQUE (phone);


--
-- Name: users users_phone_key387; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key387 UNIQUE (phone);


--
-- Name: users users_phone_key388; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key388 UNIQUE (phone);


--
-- Name: users users_phone_key389; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key389 UNIQUE (phone);


--
-- Name: users users_phone_key39; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key39 UNIQUE (phone);


--
-- Name: users users_phone_key390; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key390 UNIQUE (phone);


--
-- Name: users users_phone_key391; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key391 UNIQUE (phone);


--
-- Name: users users_phone_key392; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key392 UNIQUE (phone);


--
-- Name: users users_phone_key393; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key393 UNIQUE (phone);


--
-- Name: users users_phone_key394; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key394 UNIQUE (phone);


--
-- Name: users users_phone_key395; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key395 UNIQUE (phone);


--
-- Name: users users_phone_key396; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key396 UNIQUE (phone);


--
-- Name: users users_phone_key397; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key397 UNIQUE (phone);


--
-- Name: users users_phone_key398; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key398 UNIQUE (phone);


--
-- Name: users users_phone_key399; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key399 UNIQUE (phone);


--
-- Name: users users_phone_key4; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key4 UNIQUE (phone);


--
-- Name: users users_phone_key40; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key40 UNIQUE (phone);


--
-- Name: users users_phone_key400; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key400 UNIQUE (phone);


--
-- Name: users users_phone_key401; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key401 UNIQUE (phone);


--
-- Name: users users_phone_key402; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key402 UNIQUE (phone);


--
-- Name: users users_phone_key403; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key403 UNIQUE (phone);


--
-- Name: users users_phone_key404; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key404 UNIQUE (phone);


--
-- Name: users users_phone_key405; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key405 UNIQUE (phone);


--
-- Name: users users_phone_key406; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key406 UNIQUE (phone);


--
-- Name: users users_phone_key407; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key407 UNIQUE (phone);


--
-- Name: users users_phone_key408; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key408 UNIQUE (phone);


--
-- Name: users users_phone_key409; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key409 UNIQUE (phone);


--
-- Name: users users_phone_key41; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key41 UNIQUE (phone);


--
-- Name: users users_phone_key410; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key410 UNIQUE (phone);


--
-- Name: users users_phone_key411; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key411 UNIQUE (phone);


--
-- Name: users users_phone_key412; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key412 UNIQUE (phone);


--
-- Name: users users_phone_key413; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key413 UNIQUE (phone);


--
-- Name: users users_phone_key414; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key414 UNIQUE (phone);


--
-- Name: users users_phone_key415; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key415 UNIQUE (phone);


--
-- Name: users users_phone_key416; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key416 UNIQUE (phone);


--
-- Name: users users_phone_key417; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key417 UNIQUE (phone);


--
-- Name: users users_phone_key418; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key418 UNIQUE (phone);


--
-- Name: users users_phone_key419; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key419 UNIQUE (phone);


--
-- Name: users users_phone_key42; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key42 UNIQUE (phone);


--
-- Name: users users_phone_key420; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key420 UNIQUE (phone);


--
-- Name: users users_phone_key421; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key421 UNIQUE (phone);


--
-- Name: users users_phone_key422; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key422 UNIQUE (phone);


--
-- Name: users users_phone_key423; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key423 UNIQUE (phone);


--
-- Name: users users_phone_key424; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key424 UNIQUE (phone);


--
-- Name: users users_phone_key425; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key425 UNIQUE (phone);


--
-- Name: users users_phone_key426; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key426 UNIQUE (phone);


--
-- Name: users users_phone_key427; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key427 UNIQUE (phone);


--
-- Name: users users_phone_key428; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key428 UNIQUE (phone);


--
-- Name: users users_phone_key429; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key429 UNIQUE (phone);


--
-- Name: users users_phone_key43; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key43 UNIQUE (phone);


--
-- Name: users users_phone_key430; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key430 UNIQUE (phone);


--
-- Name: users users_phone_key431; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key431 UNIQUE (phone);


--
-- Name: users users_phone_key432; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key432 UNIQUE (phone);


--
-- Name: users users_phone_key433; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key433 UNIQUE (phone);


--
-- Name: users users_phone_key434; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key434 UNIQUE (phone);


--
-- Name: users users_phone_key435; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key435 UNIQUE (phone);


--
-- Name: users users_phone_key436; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key436 UNIQUE (phone);


--
-- Name: users users_phone_key437; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key437 UNIQUE (phone);


--
-- Name: users users_phone_key438; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key438 UNIQUE (phone);


--
-- Name: users users_phone_key439; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key439 UNIQUE (phone);


--
-- Name: users users_phone_key44; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key44 UNIQUE (phone);


--
-- Name: users users_phone_key440; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key440 UNIQUE (phone);


--
-- Name: users users_phone_key441; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key441 UNIQUE (phone);


--
-- Name: users users_phone_key442; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key442 UNIQUE (phone);


--
-- Name: users users_phone_key443; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key443 UNIQUE (phone);


--
-- Name: users users_phone_key444; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key444 UNIQUE (phone);


--
-- Name: users users_phone_key445; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key445 UNIQUE (phone);


--
-- Name: users users_phone_key446; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key446 UNIQUE (phone);


--
-- Name: users users_phone_key447; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key447 UNIQUE (phone);


--
-- Name: users users_phone_key448; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key448 UNIQUE (phone);


--
-- Name: users users_phone_key449; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key449 UNIQUE (phone);


--
-- Name: users users_phone_key45; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key45 UNIQUE (phone);


--
-- Name: users users_phone_key450; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key450 UNIQUE (phone);


--
-- Name: users users_phone_key451; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key451 UNIQUE (phone);


--
-- Name: users users_phone_key452; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key452 UNIQUE (phone);


--
-- Name: users users_phone_key453; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key453 UNIQUE (phone);


--
-- Name: users users_phone_key454; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key454 UNIQUE (phone);


--
-- Name: users users_phone_key455; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key455 UNIQUE (phone);


--
-- Name: users users_phone_key456; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key456 UNIQUE (phone);


--
-- Name: users users_phone_key457; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key457 UNIQUE (phone);


--
-- Name: users users_phone_key458; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key458 UNIQUE (phone);


--
-- Name: users users_phone_key459; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key459 UNIQUE (phone);


--
-- Name: users users_phone_key46; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key46 UNIQUE (phone);


--
-- Name: users users_phone_key460; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key460 UNIQUE (phone);


--
-- Name: users users_phone_key461; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key461 UNIQUE (phone);


--
-- Name: users users_phone_key462; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key462 UNIQUE (phone);


--
-- Name: users users_phone_key463; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key463 UNIQUE (phone);


--
-- Name: users users_phone_key464; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key464 UNIQUE (phone);


--
-- Name: users users_phone_key465; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key465 UNIQUE (phone);


--
-- Name: users users_phone_key466; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key466 UNIQUE (phone);


--
-- Name: users users_phone_key467; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key467 UNIQUE (phone);


--
-- Name: users users_phone_key468; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key468 UNIQUE (phone);


--
-- Name: users users_phone_key469; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key469 UNIQUE (phone);


--
-- Name: users users_phone_key47; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key47 UNIQUE (phone);


--
-- Name: users users_phone_key470; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key470 UNIQUE (phone);


--
-- Name: users users_phone_key471; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key471 UNIQUE (phone);


--
-- Name: users users_phone_key472; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key472 UNIQUE (phone);


--
-- Name: users users_phone_key473; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key473 UNIQUE (phone);


--
-- Name: users users_phone_key474; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key474 UNIQUE (phone);


--
-- Name: users users_phone_key475; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key475 UNIQUE (phone);


--
-- Name: users users_phone_key476; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key476 UNIQUE (phone);


--
-- Name: users users_phone_key477; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key477 UNIQUE (phone);


--
-- Name: users users_phone_key478; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key478 UNIQUE (phone);


--
-- Name: users users_phone_key479; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key479 UNIQUE (phone);


--
-- Name: users users_phone_key48; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key48 UNIQUE (phone);


--
-- Name: users users_phone_key480; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key480 UNIQUE (phone);


--
-- Name: users users_phone_key481; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key481 UNIQUE (phone);


--
-- Name: users users_phone_key482; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key482 UNIQUE (phone);


--
-- Name: users users_phone_key483; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key483 UNIQUE (phone);


--
-- Name: users users_phone_key484; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key484 UNIQUE (phone);


--
-- Name: users users_phone_key485; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key485 UNIQUE (phone);


--
-- Name: users users_phone_key486; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key486 UNIQUE (phone);


--
-- Name: users users_phone_key487; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key487 UNIQUE (phone);


--
-- Name: users users_phone_key488; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key488 UNIQUE (phone);


--
-- Name: users users_phone_key489; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key489 UNIQUE (phone);


--
-- Name: users users_phone_key49; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key49 UNIQUE (phone);


--
-- Name: users users_phone_key490; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key490 UNIQUE (phone);


--
-- Name: users users_phone_key491; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key491 UNIQUE (phone);


--
-- Name: users users_phone_key492; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key492 UNIQUE (phone);


--
-- Name: users users_phone_key493; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key493 UNIQUE (phone);


--
-- Name: users users_phone_key494; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key494 UNIQUE (phone);


--
-- Name: users users_phone_key495; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key495 UNIQUE (phone);


--
-- Name: users users_phone_key496; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key496 UNIQUE (phone);


--
-- Name: users users_phone_key497; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key497 UNIQUE (phone);


--
-- Name: users users_phone_key498; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key498 UNIQUE (phone);


--
-- Name: users users_phone_key499; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key499 UNIQUE (phone);


--
-- Name: users users_phone_key5; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key5 UNIQUE (phone);


--
-- Name: users users_phone_key50; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key50 UNIQUE (phone);


--
-- Name: users users_phone_key500; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key500 UNIQUE (phone);


--
-- Name: users users_phone_key501; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key501 UNIQUE (phone);


--
-- Name: users users_phone_key502; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key502 UNIQUE (phone);


--
-- Name: users users_phone_key503; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key503 UNIQUE (phone);


--
-- Name: users users_phone_key504; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key504 UNIQUE (phone);


--
-- Name: users users_phone_key505; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key505 UNIQUE (phone);


--
-- Name: users users_phone_key506; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key506 UNIQUE (phone);


--
-- Name: users users_phone_key507; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key507 UNIQUE (phone);


--
-- Name: users users_phone_key508; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key508 UNIQUE (phone);


--
-- Name: users users_phone_key509; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key509 UNIQUE (phone);


--
-- Name: users users_phone_key51; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key51 UNIQUE (phone);


--
-- Name: users users_phone_key510; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key510 UNIQUE (phone);


--
-- Name: users users_phone_key511; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key511 UNIQUE (phone);


--
-- Name: users users_phone_key512; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key512 UNIQUE (phone);


--
-- Name: users users_phone_key513; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key513 UNIQUE (phone);


--
-- Name: users users_phone_key514; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key514 UNIQUE (phone);


--
-- Name: users users_phone_key515; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key515 UNIQUE (phone);


--
-- Name: users users_phone_key516; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key516 UNIQUE (phone);


--
-- Name: users users_phone_key517; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key517 UNIQUE (phone);


--
-- Name: users users_phone_key518; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key518 UNIQUE (phone);


--
-- Name: users users_phone_key519; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key519 UNIQUE (phone);


--
-- Name: users users_phone_key52; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key52 UNIQUE (phone);


--
-- Name: users users_phone_key520; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key520 UNIQUE (phone);


--
-- Name: users users_phone_key521; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key521 UNIQUE (phone);


--
-- Name: users users_phone_key522; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key522 UNIQUE (phone);


--
-- Name: users users_phone_key523; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key523 UNIQUE (phone);


--
-- Name: users users_phone_key524; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key524 UNIQUE (phone);


--
-- Name: users users_phone_key525; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key525 UNIQUE (phone);


--
-- Name: users users_phone_key526; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key526 UNIQUE (phone);


--
-- Name: users users_phone_key527; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key527 UNIQUE (phone);


--
-- Name: users users_phone_key528; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key528 UNIQUE (phone);


--
-- Name: users users_phone_key529; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key529 UNIQUE (phone);


--
-- Name: users users_phone_key53; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key53 UNIQUE (phone);


--
-- Name: users users_phone_key530; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key530 UNIQUE (phone);


--
-- Name: users users_phone_key531; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key531 UNIQUE (phone);


--
-- Name: users users_phone_key532; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key532 UNIQUE (phone);


--
-- Name: users users_phone_key533; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key533 UNIQUE (phone);


--
-- Name: users users_phone_key534; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key534 UNIQUE (phone);


--
-- Name: users users_phone_key535; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key535 UNIQUE (phone);


--
-- Name: users users_phone_key536; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key536 UNIQUE (phone);


--
-- Name: users users_phone_key537; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key537 UNIQUE (phone);


--
-- Name: users users_phone_key538; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key538 UNIQUE (phone);


--
-- Name: users users_phone_key539; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key539 UNIQUE (phone);


--
-- Name: users users_phone_key54; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key54 UNIQUE (phone);


--
-- Name: users users_phone_key540; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key540 UNIQUE (phone);


--
-- Name: users users_phone_key541; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key541 UNIQUE (phone);


--
-- Name: users users_phone_key542; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key542 UNIQUE (phone);


--
-- Name: users users_phone_key543; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key543 UNIQUE (phone);


--
-- Name: users users_phone_key544; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key544 UNIQUE (phone);


--
-- Name: users users_phone_key545; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key545 UNIQUE (phone);


--
-- Name: users users_phone_key546; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key546 UNIQUE (phone);


--
-- Name: users users_phone_key547; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key547 UNIQUE (phone);


--
-- Name: users users_phone_key548; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key548 UNIQUE (phone);


--
-- Name: users users_phone_key549; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key549 UNIQUE (phone);


--
-- Name: users users_phone_key55; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key55 UNIQUE (phone);


--
-- Name: users users_phone_key550; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key550 UNIQUE (phone);


--
-- Name: users users_phone_key551; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key551 UNIQUE (phone);


--
-- Name: users users_phone_key552; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key552 UNIQUE (phone);


--
-- Name: users users_phone_key553; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key553 UNIQUE (phone);


--
-- Name: users users_phone_key554; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key554 UNIQUE (phone);


--
-- Name: users users_phone_key555; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key555 UNIQUE (phone);


--
-- Name: users users_phone_key556; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key556 UNIQUE (phone);


--
-- Name: users users_phone_key557; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key557 UNIQUE (phone);


--
-- Name: users users_phone_key558; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key558 UNIQUE (phone);


--
-- Name: users users_phone_key559; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key559 UNIQUE (phone);


--
-- Name: users users_phone_key56; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key56 UNIQUE (phone);


--
-- Name: users users_phone_key560; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key560 UNIQUE (phone);


--
-- Name: users users_phone_key561; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key561 UNIQUE (phone);


--
-- Name: users users_phone_key562; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key562 UNIQUE (phone);


--
-- Name: users users_phone_key563; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key563 UNIQUE (phone);


--
-- Name: users users_phone_key564; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key564 UNIQUE (phone);


--
-- Name: users users_phone_key565; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key565 UNIQUE (phone);


--
-- Name: users users_phone_key566; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key566 UNIQUE (phone);


--
-- Name: users users_phone_key567; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key567 UNIQUE (phone);


--
-- Name: users users_phone_key568; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key568 UNIQUE (phone);


--
-- Name: users users_phone_key569; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key569 UNIQUE (phone);


--
-- Name: users users_phone_key57; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key57 UNIQUE (phone);


--
-- Name: users users_phone_key570; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key570 UNIQUE (phone);


--
-- Name: users users_phone_key571; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key571 UNIQUE (phone);


--
-- Name: users users_phone_key572; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key572 UNIQUE (phone);


--
-- Name: users users_phone_key573; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key573 UNIQUE (phone);


--
-- Name: users users_phone_key574; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key574 UNIQUE (phone);


--
-- Name: users users_phone_key575; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key575 UNIQUE (phone);


--
-- Name: users users_phone_key576; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key576 UNIQUE (phone);


--
-- Name: users users_phone_key577; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key577 UNIQUE (phone);


--
-- Name: users users_phone_key578; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key578 UNIQUE (phone);


--
-- Name: users users_phone_key579; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key579 UNIQUE (phone);


--
-- Name: users users_phone_key58; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key58 UNIQUE (phone);


--
-- Name: users users_phone_key580; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key580 UNIQUE (phone);


--
-- Name: users users_phone_key581; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key581 UNIQUE (phone);


--
-- Name: users users_phone_key582; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key582 UNIQUE (phone);


--
-- Name: users users_phone_key583; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key583 UNIQUE (phone);


--
-- Name: users users_phone_key584; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key584 UNIQUE (phone);


--
-- Name: users users_phone_key585; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key585 UNIQUE (phone);


--
-- Name: users users_phone_key586; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key586 UNIQUE (phone);


--
-- Name: users users_phone_key587; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key587 UNIQUE (phone);


--
-- Name: users users_phone_key588; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key588 UNIQUE (phone);


--
-- Name: users users_phone_key589; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key589 UNIQUE (phone);


--
-- Name: users users_phone_key59; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key59 UNIQUE (phone);


--
-- Name: users users_phone_key590; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key590 UNIQUE (phone);


--
-- Name: users users_phone_key591; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key591 UNIQUE (phone);


--
-- Name: users users_phone_key592; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key592 UNIQUE (phone);


--
-- Name: users users_phone_key593; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key593 UNIQUE (phone);


--
-- Name: users users_phone_key594; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key594 UNIQUE (phone);


--
-- Name: users users_phone_key595; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key595 UNIQUE (phone);


--
-- Name: users users_phone_key596; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key596 UNIQUE (phone);


--
-- Name: users users_phone_key597; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key597 UNIQUE (phone);


--
-- Name: users users_phone_key598; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key598 UNIQUE (phone);


--
-- Name: users users_phone_key599; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key599 UNIQUE (phone);


--
-- Name: users users_phone_key6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key6 UNIQUE (phone);


--
-- Name: users users_phone_key60; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key60 UNIQUE (phone);


--
-- Name: users users_phone_key600; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key600 UNIQUE (phone);


--
-- Name: users users_phone_key601; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key601 UNIQUE (phone);


--
-- Name: users users_phone_key602; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key602 UNIQUE (phone);


--
-- Name: users users_phone_key603; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key603 UNIQUE (phone);


--
-- Name: users users_phone_key604; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key604 UNIQUE (phone);


--
-- Name: users users_phone_key605; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key605 UNIQUE (phone);


--
-- Name: users users_phone_key606; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key606 UNIQUE (phone);


--
-- Name: users users_phone_key607; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key607 UNIQUE (phone);


--
-- Name: users users_phone_key608; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key608 UNIQUE (phone);


--
-- Name: users users_phone_key609; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key609 UNIQUE (phone);


--
-- Name: users users_phone_key61; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key61 UNIQUE (phone);


--
-- Name: users users_phone_key610; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key610 UNIQUE (phone);


--
-- Name: users users_phone_key611; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key611 UNIQUE (phone);


--
-- Name: users users_phone_key612; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key612 UNIQUE (phone);


--
-- Name: users users_phone_key613; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key613 UNIQUE (phone);


--
-- Name: users users_phone_key614; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key614 UNIQUE (phone);


--
-- Name: users users_phone_key615; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key615 UNIQUE (phone);


--
-- Name: users users_phone_key616; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key616 UNIQUE (phone);


--
-- Name: users users_phone_key617; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key617 UNIQUE (phone);


--
-- Name: users users_phone_key618; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key618 UNIQUE (phone);


--
-- Name: users users_phone_key619; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key619 UNIQUE (phone);


--
-- Name: users users_phone_key62; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key62 UNIQUE (phone);


--
-- Name: users users_phone_key620; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key620 UNIQUE (phone);


--
-- Name: users users_phone_key621; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key621 UNIQUE (phone);


--
-- Name: users users_phone_key622; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key622 UNIQUE (phone);


--
-- Name: users users_phone_key623; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key623 UNIQUE (phone);


--
-- Name: users users_phone_key624; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key624 UNIQUE (phone);


--
-- Name: users users_phone_key625; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key625 UNIQUE (phone);


--
-- Name: users users_phone_key626; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key626 UNIQUE (phone);


--
-- Name: users users_phone_key627; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key627 UNIQUE (phone);


--
-- Name: users users_phone_key628; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key628 UNIQUE (phone);


--
-- Name: users users_phone_key629; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key629 UNIQUE (phone);


--
-- Name: users users_phone_key63; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key63 UNIQUE (phone);


--
-- Name: users users_phone_key630; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key630 UNIQUE (phone);


--
-- Name: users users_phone_key631; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key631 UNIQUE (phone);


--
-- Name: users users_phone_key632; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key632 UNIQUE (phone);


--
-- Name: users users_phone_key633; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key633 UNIQUE (phone);


--
-- Name: users users_phone_key634; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key634 UNIQUE (phone);


--
-- Name: users users_phone_key635; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key635 UNIQUE (phone);


--
-- Name: users users_phone_key636; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key636 UNIQUE (phone);


--
-- Name: users users_phone_key637; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key637 UNIQUE (phone);


--
-- Name: users users_phone_key638; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key638 UNIQUE (phone);


--
-- Name: users users_phone_key639; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key639 UNIQUE (phone);


--
-- Name: users users_phone_key64; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key64 UNIQUE (phone);


--
-- Name: users users_phone_key640; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key640 UNIQUE (phone);


--
-- Name: users users_phone_key641; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key641 UNIQUE (phone);


--
-- Name: users users_phone_key642; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key642 UNIQUE (phone);


--
-- Name: users users_phone_key643; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key643 UNIQUE (phone);


--
-- Name: users users_phone_key644; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key644 UNIQUE (phone);


--
-- Name: users users_phone_key645; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key645 UNIQUE (phone);


--
-- Name: users users_phone_key646; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key646 UNIQUE (phone);


--
-- Name: users users_phone_key647; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key647 UNIQUE (phone);


--
-- Name: users users_phone_key648; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key648 UNIQUE (phone);


--
-- Name: users users_phone_key649; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key649 UNIQUE (phone);


--
-- Name: users users_phone_key65; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key65 UNIQUE (phone);


--
-- Name: users users_phone_key650; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key650 UNIQUE (phone);


--
-- Name: users users_phone_key651; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key651 UNIQUE (phone);


--
-- Name: users users_phone_key652; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key652 UNIQUE (phone);


--
-- Name: users users_phone_key653; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key653 UNIQUE (phone);


--
-- Name: users users_phone_key654; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key654 UNIQUE (phone);


--
-- Name: users users_phone_key655; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key655 UNIQUE (phone);


--
-- Name: users users_phone_key656; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key656 UNIQUE (phone);


--
-- Name: users users_phone_key657; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key657 UNIQUE (phone);


--
-- Name: users users_phone_key658; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key658 UNIQUE (phone);


--
-- Name: users users_phone_key659; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key659 UNIQUE (phone);


--
-- Name: users users_phone_key66; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key66 UNIQUE (phone);


--
-- Name: users users_phone_key660; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key660 UNIQUE (phone);


--
-- Name: users users_phone_key661; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key661 UNIQUE (phone);


--
-- Name: users users_phone_key662; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key662 UNIQUE (phone);


--
-- Name: users users_phone_key663; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key663 UNIQUE (phone);


--
-- Name: users users_phone_key664; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key664 UNIQUE (phone);


--
-- Name: users users_phone_key665; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key665 UNIQUE (phone);


--
-- Name: users users_phone_key666; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key666 UNIQUE (phone);


--
-- Name: users users_phone_key667; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key667 UNIQUE (phone);


--
-- Name: users users_phone_key668; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key668 UNIQUE (phone);


--
-- Name: users users_phone_key669; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key669 UNIQUE (phone);


--
-- Name: users users_phone_key67; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key67 UNIQUE (phone);


--
-- Name: users users_phone_key670; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key670 UNIQUE (phone);


--
-- Name: users users_phone_key671; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key671 UNIQUE (phone);


--
-- Name: users users_phone_key672; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key672 UNIQUE (phone);


--
-- Name: users users_phone_key673; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key673 UNIQUE (phone);


--
-- Name: users users_phone_key674; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key674 UNIQUE (phone);


--
-- Name: users users_phone_key675; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key675 UNIQUE (phone);


--
-- Name: users users_phone_key676; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key676 UNIQUE (phone);


--
-- Name: users users_phone_key677; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key677 UNIQUE (phone);


--
-- Name: users users_phone_key678; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key678 UNIQUE (phone);


--
-- Name: users users_phone_key679; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key679 UNIQUE (phone);


--
-- Name: users users_phone_key68; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key68 UNIQUE (phone);


--
-- Name: users users_phone_key680; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key680 UNIQUE (phone);


--
-- Name: users users_phone_key681; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key681 UNIQUE (phone);


--
-- Name: users users_phone_key682; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key682 UNIQUE (phone);


--
-- Name: users users_phone_key683; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key683 UNIQUE (phone);


--
-- Name: users users_phone_key684; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key684 UNIQUE (phone);


--
-- Name: users users_phone_key685; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key685 UNIQUE (phone);


--
-- Name: users users_phone_key686; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key686 UNIQUE (phone);


--
-- Name: users users_phone_key687; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key687 UNIQUE (phone);


--
-- Name: users users_phone_key688; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key688 UNIQUE (phone);


--
-- Name: users users_phone_key689; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key689 UNIQUE (phone);


--
-- Name: users users_phone_key69; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key69 UNIQUE (phone);


--
-- Name: users users_phone_key690; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key690 UNIQUE (phone);


--
-- Name: users users_phone_key691; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key691 UNIQUE (phone);


--
-- Name: users users_phone_key692; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key692 UNIQUE (phone);


--
-- Name: users users_phone_key693; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key693 UNIQUE (phone);


--
-- Name: users users_phone_key694; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key694 UNIQUE (phone);


--
-- Name: users users_phone_key695; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key695 UNIQUE (phone);


--
-- Name: users users_phone_key696; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key696 UNIQUE (phone);


--
-- Name: users users_phone_key697; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key697 UNIQUE (phone);


--
-- Name: users users_phone_key698; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key698 UNIQUE (phone);


--
-- Name: users users_phone_key699; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key699 UNIQUE (phone);


--
-- Name: users users_phone_key7; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key7 UNIQUE (phone);


--
-- Name: users users_phone_key70; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key70 UNIQUE (phone);


--
-- Name: users users_phone_key700; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key700 UNIQUE (phone);


--
-- Name: users users_phone_key701; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key701 UNIQUE (phone);


--
-- Name: users users_phone_key702; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key702 UNIQUE (phone);


--
-- Name: users users_phone_key703; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key703 UNIQUE (phone);


--
-- Name: users users_phone_key704; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key704 UNIQUE (phone);


--
-- Name: users users_phone_key705; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key705 UNIQUE (phone);


--
-- Name: users users_phone_key706; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key706 UNIQUE (phone);


--
-- Name: users users_phone_key707; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key707 UNIQUE (phone);


--
-- Name: users users_phone_key708; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key708 UNIQUE (phone);


--
-- Name: users users_phone_key709; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key709 UNIQUE (phone);


--
-- Name: users users_phone_key71; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key71 UNIQUE (phone);


--
-- Name: users users_phone_key710; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key710 UNIQUE (phone);


--
-- Name: users users_phone_key711; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key711 UNIQUE (phone);


--
-- Name: users users_phone_key712; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key712 UNIQUE (phone);


--
-- Name: users users_phone_key713; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key713 UNIQUE (phone);


--
-- Name: users users_phone_key714; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key714 UNIQUE (phone);


--
-- Name: users users_phone_key715; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key715 UNIQUE (phone);


--
-- Name: users users_phone_key716; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key716 UNIQUE (phone);


--
-- Name: users users_phone_key717; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key717 UNIQUE (phone);


--
-- Name: users users_phone_key718; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key718 UNIQUE (phone);


--
-- Name: users users_phone_key719; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key719 UNIQUE (phone);


--
-- Name: users users_phone_key72; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key72 UNIQUE (phone);


--
-- Name: users users_phone_key720; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key720 UNIQUE (phone);


--
-- Name: users users_phone_key721; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key721 UNIQUE (phone);


--
-- Name: users users_phone_key722; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key722 UNIQUE (phone);


--
-- Name: users users_phone_key723; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key723 UNIQUE (phone);


--
-- Name: users users_phone_key724; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key724 UNIQUE (phone);


--
-- Name: users users_phone_key725; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key725 UNIQUE (phone);


--
-- Name: users users_phone_key726; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key726 UNIQUE (phone);


--
-- Name: users users_phone_key727; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key727 UNIQUE (phone);


--
-- Name: users users_phone_key728; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key728 UNIQUE (phone);


--
-- Name: users users_phone_key729; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key729 UNIQUE (phone);


--
-- Name: users users_phone_key73; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key73 UNIQUE (phone);


--
-- Name: users users_phone_key730; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key730 UNIQUE (phone);


--
-- Name: users users_phone_key731; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key731 UNIQUE (phone);


--
-- Name: users users_phone_key732; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key732 UNIQUE (phone);


--
-- Name: users users_phone_key733; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key733 UNIQUE (phone);


--
-- Name: users users_phone_key734; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key734 UNIQUE (phone);


--
-- Name: users users_phone_key735; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key735 UNIQUE (phone);


--
-- Name: users users_phone_key736; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key736 UNIQUE (phone);


--
-- Name: users users_phone_key737; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key737 UNIQUE (phone);


--
-- Name: users users_phone_key738; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key738 UNIQUE (phone);


--
-- Name: users users_phone_key739; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key739 UNIQUE (phone);


--
-- Name: users users_phone_key74; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key74 UNIQUE (phone);


--
-- Name: users users_phone_key740; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key740 UNIQUE (phone);


--
-- Name: users users_phone_key741; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key741 UNIQUE (phone);


--
-- Name: users users_phone_key742; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key742 UNIQUE (phone);


--
-- Name: users users_phone_key743; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key743 UNIQUE (phone);


--
-- Name: users users_phone_key744; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key744 UNIQUE (phone);


--
-- Name: users users_phone_key745; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key745 UNIQUE (phone);


--
-- Name: users users_phone_key746; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key746 UNIQUE (phone);


--
-- Name: users users_phone_key747; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key747 UNIQUE (phone);


--
-- Name: users users_phone_key748; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key748 UNIQUE (phone);


--
-- Name: users users_phone_key749; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key749 UNIQUE (phone);


--
-- Name: users users_phone_key75; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key75 UNIQUE (phone);


--
-- Name: users users_phone_key750; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key750 UNIQUE (phone);


--
-- Name: users users_phone_key751; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key751 UNIQUE (phone);


--
-- Name: users users_phone_key752; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key752 UNIQUE (phone);


--
-- Name: users users_phone_key753; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key753 UNIQUE (phone);


--
-- Name: users users_phone_key754; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key754 UNIQUE (phone);


--
-- Name: users users_phone_key755; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key755 UNIQUE (phone);


--
-- Name: users users_phone_key756; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key756 UNIQUE (phone);


--
-- Name: users users_phone_key757; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key757 UNIQUE (phone);


--
-- Name: users users_phone_key758; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key758 UNIQUE (phone);


--
-- Name: users users_phone_key759; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key759 UNIQUE (phone);


--
-- Name: users users_phone_key76; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key76 UNIQUE (phone);


--
-- Name: users users_phone_key760; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key760 UNIQUE (phone);


--
-- Name: users users_phone_key761; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key761 UNIQUE (phone);


--
-- Name: users users_phone_key762; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key762 UNIQUE (phone);


--
-- Name: users users_phone_key763; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key763 UNIQUE (phone);


--
-- Name: users users_phone_key764; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key764 UNIQUE (phone);


--
-- Name: users users_phone_key765; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key765 UNIQUE (phone);


--
-- Name: users users_phone_key766; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key766 UNIQUE (phone);


--
-- Name: users users_phone_key767; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key767 UNIQUE (phone);


--
-- Name: users users_phone_key768; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key768 UNIQUE (phone);


--
-- Name: users users_phone_key769; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key769 UNIQUE (phone);


--
-- Name: users users_phone_key77; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key77 UNIQUE (phone);


--
-- Name: users users_phone_key770; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key770 UNIQUE (phone);


--
-- Name: users users_phone_key771; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key771 UNIQUE (phone);


--
-- Name: users users_phone_key772; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key772 UNIQUE (phone);


--
-- Name: users users_phone_key773; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key773 UNIQUE (phone);


--
-- Name: users users_phone_key774; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key774 UNIQUE (phone);


--
-- Name: users users_phone_key775; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key775 UNIQUE (phone);


--
-- Name: users users_phone_key776; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key776 UNIQUE (phone);


--
-- Name: users users_phone_key777; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key777 UNIQUE (phone);


--
-- Name: users users_phone_key778; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key778 UNIQUE (phone);


--
-- Name: users users_phone_key779; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key779 UNIQUE (phone);


--
-- Name: users users_phone_key78; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key78 UNIQUE (phone);


--
-- Name: users users_phone_key780; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key780 UNIQUE (phone);


--
-- Name: users users_phone_key781; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key781 UNIQUE (phone);


--
-- Name: users users_phone_key782; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key782 UNIQUE (phone);


--
-- Name: users users_phone_key783; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key783 UNIQUE (phone);


--
-- Name: users users_phone_key784; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key784 UNIQUE (phone);


--
-- Name: users users_phone_key785; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key785 UNIQUE (phone);


--
-- Name: users users_phone_key786; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key786 UNIQUE (phone);


--
-- Name: users users_phone_key787; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key787 UNIQUE (phone);


--
-- Name: users users_phone_key788; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key788 UNIQUE (phone);


--
-- Name: users users_phone_key789; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key789 UNIQUE (phone);


--
-- Name: users users_phone_key79; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key79 UNIQUE (phone);


--
-- Name: users users_phone_key790; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key790 UNIQUE (phone);


--
-- Name: users users_phone_key791; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key791 UNIQUE (phone);


--
-- Name: users users_phone_key792; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key792 UNIQUE (phone);


--
-- Name: users users_phone_key793; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key793 UNIQUE (phone);


--
-- Name: users users_phone_key794; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key794 UNIQUE (phone);


--
-- Name: users users_phone_key795; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key795 UNIQUE (phone);


--
-- Name: users users_phone_key796; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key796 UNIQUE (phone);


--
-- Name: users users_phone_key797; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key797 UNIQUE (phone);


--
-- Name: users users_phone_key798; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key798 UNIQUE (phone);


--
-- Name: users users_phone_key799; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key799 UNIQUE (phone);


--
-- Name: users users_phone_key8; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key8 UNIQUE (phone);


--
-- Name: users users_phone_key80; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key80 UNIQUE (phone);


--
-- Name: users users_phone_key800; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key800 UNIQUE (phone);


--
-- Name: users users_phone_key801; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key801 UNIQUE (phone);


--
-- Name: users users_phone_key802; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key802 UNIQUE (phone);


--
-- Name: users users_phone_key803; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key803 UNIQUE (phone);


--
-- Name: users users_phone_key804; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key804 UNIQUE (phone);


--
-- Name: users users_phone_key805; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key805 UNIQUE (phone);


--
-- Name: users users_phone_key806; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key806 UNIQUE (phone);


--
-- Name: users users_phone_key807; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key807 UNIQUE (phone);


--
-- Name: users users_phone_key808; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key808 UNIQUE (phone);


--
-- Name: users users_phone_key809; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key809 UNIQUE (phone);


--
-- Name: users users_phone_key81; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key81 UNIQUE (phone);


--
-- Name: users users_phone_key810; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key810 UNIQUE (phone);


--
-- Name: users users_phone_key811; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key811 UNIQUE (phone);


--
-- Name: users users_phone_key812; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key812 UNIQUE (phone);


--
-- Name: users users_phone_key813; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key813 UNIQUE (phone);


--
-- Name: users users_phone_key814; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key814 UNIQUE (phone);


--
-- Name: users users_phone_key815; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key815 UNIQUE (phone);


--
-- Name: users users_phone_key816; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key816 UNIQUE (phone);


--
-- Name: users users_phone_key817; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key817 UNIQUE (phone);


--
-- Name: users users_phone_key818; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key818 UNIQUE (phone);


--
-- Name: users users_phone_key819; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key819 UNIQUE (phone);


--
-- Name: users users_phone_key82; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key82 UNIQUE (phone);


--
-- Name: users users_phone_key820; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key820 UNIQUE (phone);


--
-- Name: users users_phone_key821; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key821 UNIQUE (phone);


--
-- Name: users users_phone_key822; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key822 UNIQUE (phone);


--
-- Name: users users_phone_key823; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key823 UNIQUE (phone);


--
-- Name: users users_phone_key824; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key824 UNIQUE (phone);


--
-- Name: users users_phone_key825; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key825 UNIQUE (phone);


--
-- Name: users users_phone_key826; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key826 UNIQUE (phone);


--
-- Name: users users_phone_key827; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key827 UNIQUE (phone);


--
-- Name: users users_phone_key828; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key828 UNIQUE (phone);


--
-- Name: users users_phone_key829; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key829 UNIQUE (phone);


--
-- Name: users users_phone_key83; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key83 UNIQUE (phone);


--
-- Name: users users_phone_key830; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key830 UNIQUE (phone);


--
-- Name: users users_phone_key831; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key831 UNIQUE (phone);


--
-- Name: users users_phone_key832; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key832 UNIQUE (phone);


--
-- Name: users users_phone_key833; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key833 UNIQUE (phone);


--
-- Name: users users_phone_key834; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key834 UNIQUE (phone);


--
-- Name: users users_phone_key835; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key835 UNIQUE (phone);


--
-- Name: users users_phone_key836; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key836 UNIQUE (phone);


--
-- Name: users users_phone_key837; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key837 UNIQUE (phone);


--
-- Name: users users_phone_key838; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key838 UNIQUE (phone);


--
-- Name: users users_phone_key839; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key839 UNIQUE (phone);


--
-- Name: users users_phone_key84; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key84 UNIQUE (phone);


--
-- Name: users users_phone_key840; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key840 UNIQUE (phone);


--
-- Name: users users_phone_key841; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key841 UNIQUE (phone);


--
-- Name: users users_phone_key842; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key842 UNIQUE (phone);


--
-- Name: users users_phone_key843; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key843 UNIQUE (phone);


--
-- Name: users users_phone_key844; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key844 UNIQUE (phone);


--
-- Name: users users_phone_key845; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key845 UNIQUE (phone);


--
-- Name: users users_phone_key846; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key846 UNIQUE (phone);


--
-- Name: users users_phone_key847; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key847 UNIQUE (phone);


--
-- Name: users users_phone_key848; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key848 UNIQUE (phone);


--
-- Name: users users_phone_key849; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key849 UNIQUE (phone);


--
-- Name: users users_phone_key85; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key85 UNIQUE (phone);


--
-- Name: users users_phone_key850; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key850 UNIQUE (phone);


--
-- Name: users users_phone_key851; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key851 UNIQUE (phone);


--
-- Name: users users_phone_key852; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key852 UNIQUE (phone);


--
-- Name: users users_phone_key853; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key853 UNIQUE (phone);


--
-- Name: users users_phone_key854; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key854 UNIQUE (phone);


--
-- Name: users users_phone_key855; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key855 UNIQUE (phone);


--
-- Name: users users_phone_key856; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key856 UNIQUE (phone);


--
-- Name: users users_phone_key857; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key857 UNIQUE (phone);


--
-- Name: users users_phone_key858; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key858 UNIQUE (phone);


--
-- Name: users users_phone_key859; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key859 UNIQUE (phone);


--
-- Name: users users_phone_key86; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key86 UNIQUE (phone);


--
-- Name: users users_phone_key860; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key860 UNIQUE (phone);


--
-- Name: users users_phone_key861; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key861 UNIQUE (phone);


--
-- Name: users users_phone_key862; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key862 UNIQUE (phone);


--
-- Name: users users_phone_key863; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key863 UNIQUE (phone);


--
-- Name: users users_phone_key864; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key864 UNIQUE (phone);


--
-- Name: users users_phone_key865; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key865 UNIQUE (phone);


--
-- Name: users users_phone_key866; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key866 UNIQUE (phone);


--
-- Name: users users_phone_key867; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key867 UNIQUE (phone);


--
-- Name: users users_phone_key868; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key868 UNIQUE (phone);


--
-- Name: users users_phone_key869; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key869 UNIQUE (phone);


--
-- Name: users users_phone_key87; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key87 UNIQUE (phone);


--
-- Name: users users_phone_key870; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key870 UNIQUE (phone);


--
-- Name: users users_phone_key871; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key871 UNIQUE (phone);


--
-- Name: users users_phone_key872; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key872 UNIQUE (phone);


--
-- Name: users users_phone_key873; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key873 UNIQUE (phone);


--
-- Name: users users_phone_key874; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key874 UNIQUE (phone);


--
-- Name: users users_phone_key875; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key875 UNIQUE (phone);


--
-- Name: users users_phone_key876; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key876 UNIQUE (phone);


--
-- Name: users users_phone_key877; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key877 UNIQUE (phone);


--
-- Name: users users_phone_key878; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key878 UNIQUE (phone);


--
-- Name: users users_phone_key879; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key879 UNIQUE (phone);


--
-- Name: users users_phone_key88; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key88 UNIQUE (phone);


--
-- Name: users users_phone_key880; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key880 UNIQUE (phone);


--
-- Name: users users_phone_key881; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key881 UNIQUE (phone);


--
-- Name: users users_phone_key882; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key882 UNIQUE (phone);


--
-- Name: users users_phone_key883; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key883 UNIQUE (phone);


--
-- Name: users users_phone_key884; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key884 UNIQUE (phone);


--
-- Name: users users_phone_key885; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key885 UNIQUE (phone);


--
-- Name: users users_phone_key886; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key886 UNIQUE (phone);


--
-- Name: users users_phone_key887; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key887 UNIQUE (phone);


--
-- Name: users users_phone_key888; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key888 UNIQUE (phone);


--
-- Name: users users_phone_key889; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key889 UNIQUE (phone);


--
-- Name: users users_phone_key89; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key89 UNIQUE (phone);


--
-- Name: users users_phone_key890; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key890 UNIQUE (phone);


--
-- Name: users users_phone_key891; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key891 UNIQUE (phone);


--
-- Name: users users_phone_key892; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key892 UNIQUE (phone);


--
-- Name: users users_phone_key893; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key893 UNIQUE (phone);


--
-- Name: users users_phone_key894; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key894 UNIQUE (phone);


--
-- Name: users users_phone_key895; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key895 UNIQUE (phone);


--
-- Name: users users_phone_key896; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key896 UNIQUE (phone);


--
-- Name: users users_phone_key897; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key897 UNIQUE (phone);


--
-- Name: users users_phone_key898; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key898 UNIQUE (phone);


--
-- Name: users users_phone_key899; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key899 UNIQUE (phone);


--
-- Name: users users_phone_key9; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key9 UNIQUE (phone);


--
-- Name: users users_phone_key90; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key90 UNIQUE (phone);


--
-- Name: users users_phone_key900; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key900 UNIQUE (phone);


--
-- Name: users users_phone_key901; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key901 UNIQUE (phone);


--
-- Name: users users_phone_key902; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key902 UNIQUE (phone);


--
-- Name: users users_phone_key903; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key903 UNIQUE (phone);


--
-- Name: users users_phone_key904; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key904 UNIQUE (phone);


--
-- Name: users users_phone_key905; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key905 UNIQUE (phone);


--
-- Name: users users_phone_key906; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key906 UNIQUE (phone);


--
-- Name: users users_phone_key907; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key907 UNIQUE (phone);


--
-- Name: users users_phone_key908; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key908 UNIQUE (phone);


--
-- Name: users users_phone_key909; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key909 UNIQUE (phone);


--
-- Name: users users_phone_key91; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key91 UNIQUE (phone);


--
-- Name: users users_phone_key910; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key910 UNIQUE (phone);


--
-- Name: users users_phone_key911; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key911 UNIQUE (phone);


--
-- Name: users users_phone_key912; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key912 UNIQUE (phone);


--
-- Name: users users_phone_key913; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key913 UNIQUE (phone);


--
-- Name: users users_phone_key914; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key914 UNIQUE (phone);


--
-- Name: users users_phone_key915; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key915 UNIQUE (phone);


--
-- Name: users users_phone_key916; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key916 UNIQUE (phone);


--
-- Name: users users_phone_key917; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key917 UNIQUE (phone);


--
-- Name: users users_phone_key918; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key918 UNIQUE (phone);


--
-- Name: users users_phone_key919; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key919 UNIQUE (phone);


--
-- Name: users users_phone_key92; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key92 UNIQUE (phone);


--
-- Name: users users_phone_key920; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key920 UNIQUE (phone);


--
-- Name: users users_phone_key921; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key921 UNIQUE (phone);


--
-- Name: users users_phone_key922; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key922 UNIQUE (phone);


--
-- Name: users users_phone_key923; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key923 UNIQUE (phone);


--
-- Name: users users_phone_key924; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key924 UNIQUE (phone);


--
-- Name: users users_phone_key925; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key925 UNIQUE (phone);


--
-- Name: users users_phone_key926; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key926 UNIQUE (phone);


--
-- Name: users users_phone_key927; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key927 UNIQUE (phone);


--
-- Name: users users_phone_key928; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key928 UNIQUE (phone);


--
-- Name: users users_phone_key929; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key929 UNIQUE (phone);


--
-- Name: users users_phone_key93; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key93 UNIQUE (phone);


--
-- Name: users users_phone_key930; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key930 UNIQUE (phone);


--
-- Name: users users_phone_key931; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key931 UNIQUE (phone);


--
-- Name: users users_phone_key932; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key932 UNIQUE (phone);


--
-- Name: users users_phone_key933; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key933 UNIQUE (phone);


--
-- Name: users users_phone_key934; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key934 UNIQUE (phone);


--
-- Name: users users_phone_key935; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key935 UNIQUE (phone);


--
-- Name: users users_phone_key936; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key936 UNIQUE (phone);


--
-- Name: users users_phone_key937; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key937 UNIQUE (phone);


--
-- Name: users users_phone_key938; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key938 UNIQUE (phone);


--
-- Name: users users_phone_key939; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key939 UNIQUE (phone);


--
-- Name: users users_phone_key94; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key94 UNIQUE (phone);


--
-- Name: users users_phone_key940; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key940 UNIQUE (phone);


--
-- Name: users users_phone_key941; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key941 UNIQUE (phone);


--
-- Name: users users_phone_key942; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key942 UNIQUE (phone);


--
-- Name: users users_phone_key943; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key943 UNIQUE (phone);


--
-- Name: users users_phone_key944; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key944 UNIQUE (phone);


--
-- Name: users users_phone_key945; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key945 UNIQUE (phone);


--
-- Name: users users_phone_key946; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key946 UNIQUE (phone);


--
-- Name: users users_phone_key947; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key947 UNIQUE (phone);


--
-- Name: users users_phone_key948; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key948 UNIQUE (phone);


--
-- Name: users users_phone_key949; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key949 UNIQUE (phone);


--
-- Name: users users_phone_key95; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key95 UNIQUE (phone);


--
-- Name: users users_phone_key950; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key950 UNIQUE (phone);


--
-- Name: users users_phone_key951; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key951 UNIQUE (phone);


--
-- Name: users users_phone_key952; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key952 UNIQUE (phone);


--
-- Name: users users_phone_key953; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key953 UNIQUE (phone);


--
-- Name: users users_phone_key96; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key96 UNIQUE (phone);


--
-- Name: users users_phone_key97; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key97 UNIQUE (phone);


--
-- Name: users users_phone_key98; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key98 UNIQUE (phone);


--
-- Name: users users_phone_key99; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key99 UNIQUE (phone);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: admin_users_email_uq; Type: INDEX; Schema: admin; Owner: -
--

CREATE UNIQUE INDEX admin_users_email_uq ON admin.admin_users USING btree (lower((email)::text)) WHERE (deleted_at IS NULL);


--
-- Name: User_email_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "User_email_key" ON public."User" USING btree (email);


--
-- Name: addresses_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX addresses_user_id ON public.addresses USING btree (user_id);


--
-- Name: addresses_user_id_is_default; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX addresses_user_id_is_default ON public.addresses USING btree (user_id, is_default);


--
-- Name: cart_items_cart_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cart_items_cart_id ON public.cart_items USING btree (cart_id);


--
-- Name: cart_items_cart_id_product_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX cart_items_cart_id_product_id ON public.cart_items USING btree (cart_id, product_id);


--
-- Name: cart_items_product_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cart_items_product_id ON public.cart_items USING btree (product_id);


--
-- Name: carts_applied_coupon_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX carts_applied_coupon_id ON public.carts USING btree (applied_coupon_id);


--
-- Name: carts_session_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX carts_session_id ON public.carts USING btree (session_id);


--
-- Name: carts_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX carts_user_id ON public.carts USING btree (user_id);


--
-- Name: cash_deposits_driver_id_deposited_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cash_deposits_driver_id_deposited_at ON public.cash_deposits USING btree (driver_id, deposited_at);


--
-- Name: coupon_redemptions_coupon_id_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX coupon_redemptions_coupon_id_status ON public.coupon_redemptions USING btree (coupon_id, status);


--
-- Name: coupon_redemptions_coupon_id_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX coupon_redemptions_coupon_id_user_id ON public.coupon_redemptions USING btree (coupon_id, user_id);


--
-- Name: coupon_redemptions_order_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coupon_redemptions_order_id ON public.coupon_redemptions USING btree (order_id);


--
-- Name: coupons_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coupons_code ON public.coupons USING btree (code);


--
-- Name: coupons_is_active_start_at_end_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX coupons_is_active_start_at_end_at ON public.coupons USING btree (is_active, start_at, end_at);


--
-- Name: coupons_scope; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX coupons_scope ON public.coupons USING btree (scope);


--
-- Name: deliveries_driver_id_cash_deposit_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX deliveries_driver_id_cash_deposit_id ON public.deliveries USING btree (driver_id, cash_deposit_id);


--
-- Name: deliveries_driver_id_delivered_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX deliveries_driver_id_delivered_at ON public.deliveries USING btree (driver_id, delivered_at);


--
-- Name: deliveries_driver_id_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX deliveries_driver_id_status ON public.deliveries USING btree (driver_id, status);


--
-- Name: deliveries_kitchen_id_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX deliveries_kitchen_id_status ON public.deliveries USING btree (kitchen_id, status);


--
-- Name: delivery_status_logs_delivery_id_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX delivery_status_logs_delivery_id_created_at ON public.delivery_status_logs USING btree (delivery_id, created_at);


--
-- Name: driver_documents_driver_id_doc_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX driver_documents_driver_id_doc_type ON public.driver_documents USING btree (driver_id, doc_type);


--
-- Name: driver_kitchens_driver_id_kitchen_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX driver_kitchens_driver_id_kitchen_id ON public.driver_kitchens USING btree (driver_id, kitchen_id);


--
-- Name: driver_kitchens_kitchen_id_is_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX driver_kitchens_kitchen_id_is_active ON public.driver_kitchens USING btree (kitchen_id, is_active);


--
-- Name: driver_otps_mobile_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX driver_otps_mobile_created_at ON public.driver_otps USING btree (mobile, created_at);


--
-- Name: driver_review_driver_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX driver_review_driver_id ON public.driver_review USING btree (driver_id);


--
-- Name: driver_review_rating; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX driver_review_rating ON public.driver_review USING btree (rating);


--
-- Name: driver_review_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX driver_review_user_id ON public.driver_review USING btree (user_id);


--
-- Name: drivers_status_is_online; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX drivers_status_is_online ON public.drivers USING btree (status, is_online);


--
-- Name: kitchen_inventory_kitchen_id_is_available; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX kitchen_inventory_kitchen_id_is_available ON public.kitchen_inventory USING btree (kitchen_id, is_available);


--
-- Name: kitchen_inventory_kitchen_id_product_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX kitchen_inventory_kitchen_id_product_id ON public.kitchen_inventory USING btree (kitchen_id, product_id);


--
-- Name: kitchen_inventory_product_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX kitchen_inventory_product_id ON public.kitchen_inventory USING btree (product_id);


--
-- Name: kitchen_users_kitchen_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX kitchen_users_kitchen_id ON public.kitchen_users USING btree (kitchen_id);


--
-- Name: kitchen_users_kitchen_id_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX kitchen_users_kitchen_id_role ON public.kitchen_users USING btree (kitchen_id, role);


--
-- Name: kitchens_accepting_orders; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX kitchens_accepting_orders ON public.kitchens USING btree (accepting_orders);


--
-- Name: kitchens_city; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX kitchens_city ON public.kitchens USING btree (city);


--
-- Name: kitchens_is_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX kitchens_is_active ON public.kitchens USING btree (is_active);


--
-- Name: kitchens_kitchen_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX kitchens_kitchen_code ON public.kitchens USING btree (kitchen_code);


--
-- Name: login_history_attempted_kitchen_code; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX login_history_attempted_kitchen_code ON public.login_history USING btree (attempted_kitchen_code);


--
-- Name: login_history_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX login_history_created_at ON public.login_history USING btree (created_at);


--
-- Name: login_history_kitchen_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX login_history_kitchen_user_id ON public.login_history USING btree (kitchen_user_id);


--
-- Name: login_history_success; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX login_history_success ON public.login_history USING btree (success);


--
-- Name: order_items_order_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX order_items_order_id ON public.order_items USING btree (order_id);


--
-- Name: order_items_product_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX order_items_product_id ON public.order_items USING btree (product_id);


--
-- Name: orders_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_created_at ON public.orders USING btree (created_at);


--
-- Name: orders_kitchen_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_kitchen_id ON public.orders USING btree (kitchen_id);


--
-- Name: orders_order_number; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX orders_order_number ON public.orders USING btree (order_number);


--
-- Name: orders_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_status ON public.orders USING btree (status);


--
-- Name: orders_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_user_id ON public.orders USING btree (user_id);


--
-- Name: payments_order_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX payments_order_id ON public.payments USING btree (order_id);


--
-- Name: payments_razorpay_order_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX payments_razorpay_order_id ON public.payments USING btree (razorpay_order_id);


--
-- Name: payments_razorpay_payment_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX payments_razorpay_payment_id ON public.payments USING btree (razorpay_payment_id);


--
-- Name: payments_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX payments_status ON public.payments USING btree (status);


--
-- Name: product_review_product_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_review_product_id ON public.product_review USING btree (product_id);


--
-- Name: product_review_rating; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_review_rating ON public.product_review USING btree (rating);


--
-- Name: product_review_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_review_user_id ON public.product_review USING btree (user_id);


--
-- Name: products_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_category ON public.products USING btree (category);


--
-- Name: products_is_available; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_is_available ON public.products USING btree (is_available);


--
-- Name: products_is_featured; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_is_featured ON public.products USING btree (is_featured);


--
-- Name: products_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_slug ON public.products USING btree (slug);


--
-- Name: refunds_payment_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX refunds_payment_id ON public.refunds USING btree (payment_id);


--
-- Name: refunds_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX refunds_status ON public.refunds USING btree (status);


--
-- Name: sessions_device_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sessions_device_id ON public.sessions USING btree (device_id);


--
-- Name: sessions_kitchen_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sessions_kitchen_user_id ON public.sessions USING btree (kitchen_user_id);


--
-- Name: sessions_kitchen_user_id_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sessions_kitchen_user_id_status ON public.sessions USING btree (kitchen_user_id, status);


--
-- Name: admin_users admin_users_role_id_fkey; Type: FK CONSTRAINT; Schema: admin; Owner: -
--

ALTER TABLE ONLY admin.admin_users
    ADD CONSTRAINT admin_users_role_id_fkey FOREIGN KEY (role_id) REFERENCES admin.roles(id);


--
-- Name: addresses addresses_kitchen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT addresses_kitchen_id_fkey FOREIGN KEY (kitchen_id) REFERENCES public.kitchens(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: addresses addresses_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT addresses_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE;


--
-- Name: cart_items cart_items_cart_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_cart_id_fkey FOREIGN KEY (cart_id) REFERENCES public.carts(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cart_items cart_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON UPDATE CASCADE;


--
-- Name: carts carts_applied_coupon_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_applied_coupon_id_fkey FOREIGN KEY (applied_coupon_id) REFERENCES public.coupons(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: carts carts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: cash_deposits cash_deposits_driver_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cash_deposits
    ADD CONSTRAINT cash_deposits_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON UPDATE CASCADE;


--
-- Name: cash_deposits cash_deposits_kitchen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cash_deposits
    ADD CONSTRAINT cash_deposits_kitchen_id_fkey FOREIGN KEY (kitchen_id) REFERENCES public.kitchens(id) ON UPDATE CASCADE;


--
-- Name: coupon_redemptions coupon_redemptions_coupon_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupon_redemptions
    ADD CONSTRAINT coupon_redemptions_coupon_id_fkey FOREIGN KEY (coupon_id) REFERENCES public.coupons(id) ON UPDATE CASCADE;


--
-- Name: coupon_redemptions coupon_redemptions_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupon_redemptions
    ADD CONSTRAINT coupon_redemptions_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON UPDATE CASCADE;


--
-- Name: coupon_redemptions coupon_redemptions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupon_redemptions
    ADD CONSTRAINT coupon_redemptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE;


--
-- Name: deliveries deliveries_cash_deposit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deliveries
    ADD CONSTRAINT deliveries_cash_deposit_id_fkey FOREIGN KEY (cash_deposit_id) REFERENCES public.cash_deposits(id) ON UPDATE CASCADE;


--
-- Name: deliveries deliveries_driver_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deliveries
    ADD CONSTRAINT deliveries_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: deliveries deliveries_kitchen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deliveries
    ADD CONSTRAINT deliveries_kitchen_id_fkey FOREIGN KEY (kitchen_id) REFERENCES public.kitchens(id) ON UPDATE CASCADE;


--
-- Name: deliveries deliveries_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deliveries
    ADD CONSTRAINT deliveries_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON UPDATE CASCADE;


--
-- Name: delivery_status_logs delivery_status_logs_delivery_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.delivery_status_logs
    ADD CONSTRAINT delivery_status_logs_delivery_id_fkey FOREIGN KEY (delivery_id) REFERENCES public.deliveries(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: driver_documents driver_documents_driver_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_documents
    ADD CONSTRAINT driver_documents_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON UPDATE CASCADE;


--
-- Name: driver_kitchens driver_kitchens_driver_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_kitchens
    ADD CONSTRAINT driver_kitchens_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON UPDATE CASCADE;


--
-- Name: driver_kitchens driver_kitchens_kitchen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_kitchens
    ADD CONSTRAINT driver_kitchens_kitchen_id_fkey FOREIGN KEY (kitchen_id) REFERENCES public.kitchens(id) ON UPDATE CASCADE;


--
-- Name: driver_review driver_review_delivery_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_review
    ADD CONSTRAINT driver_review_delivery_id_fkey FOREIGN KEY (delivery_id) REFERENCES public.deliveries(id) ON UPDATE CASCADE;


--
-- Name: driver_review driver_review_driver_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_review
    ADD CONSTRAINT driver_review_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON UPDATE CASCADE;


--
-- Name: driver_review driver_review_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_review
    ADD CONSTRAINT driver_review_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE;


--
-- Name: kitchen_inventory kitchen_inventory_kitchen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchen_inventory
    ADD CONSTRAINT kitchen_inventory_kitchen_id_fkey FOREIGN KEY (kitchen_id) REFERENCES public.kitchens(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: kitchen_inventory kitchen_inventory_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchen_inventory
    ADD CONSTRAINT kitchen_inventory_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: kitchen_users kitchen_users_kitchen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kitchen_users
    ADD CONSTRAINT kitchen_users_kitchen_id_fkey FOREIGN KEY (kitchen_id) REFERENCES public.kitchens(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: login_history login_history_kitchen_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login_history
    ADD CONSTRAINT login_history_kitchen_user_id_fkey FOREIGN KEY (kitchen_user_id) REFERENCES public.kitchen_users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: login_history login_history_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login_history
    ADD CONSTRAINT login_history_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.sessions(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_items order_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON UPDATE CASCADE;


--
-- Name: orders orders_address_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_address_id_fkey FOREIGN KEY (address_id) REFERENCES public.addresses(id) ON UPDATE CASCADE;


--
-- Name: orders orders_coupon_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_coupon_id_fkey FOREIGN KEY (coupon_id) REFERENCES public.coupons(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: orders orders_kitchen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_kitchen_id_fkey FOREIGN KEY (kitchen_id) REFERENCES public.kitchens(id) ON UPDATE CASCADE;


--
-- Name: orders orders_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE;


--
-- Name: payments payments_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_review product_review_order_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_review
    ADD CONSTRAINT product_review_order_item_id_fkey FOREIGN KEY (order_item_id) REFERENCES public.order_items(id) ON UPDATE CASCADE;


--
-- Name: product_review product_review_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_review
    ADD CONSTRAINT product_review_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON UPDATE CASCADE;


--
-- Name: product_review product_review_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_review
    ADD CONSTRAINT product_review_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE;


--
-- Name: refunds refunds_payment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES public.payments(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: sessions sessions_kitchen_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_kitchen_user_id_fkey FOREIGN KEY (kitchen_user_id) REFERENCES public.kitchen_users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict ZKZlVVo1oNzYgi6F2hs6aSry0t1b98j4M1V7JLtX8hQ2GgSgMqrXb0VbGYV8mPo
