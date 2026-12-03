--
-- PostgreSQL database dump
--

\restrict dL2Ct6lWfbkXJij1FMsj3qWMbc4TAcYL9qUG9Fi192mJhZf4or260n0ZaOk71qe

-- Dumped from database version 18.7
-- Dumped by pg_dump version 18.7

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
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: update_modified_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_modified_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: admin_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admin_sessions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    admin_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    last_activity timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    revoked_at timestamp with time zone
);


--
-- Name: admin_users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admin_users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    username character varying(100) NOT NULL,
    password_hash text NOT NULL,
    role character varying(30) DEFAULT 'support'::character varying NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT admin_users_role_check CHECK (((role)::text = ANY ((ARRAY['admin'::character varying, 'support'::character varying, 'sales'::character varying])::text[])))
);


--
-- Name: admins; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admins (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    username character varying(40) NOT NULL,
    password_hash text NOT NULL,
    full_name character varying(100) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: consultation_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.consultation_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    customer_id uuid NOT NULL,
    service character varying(150) NOT NULL,
    description text,
    status character varying(30) DEFAULT 'pending'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT consultation_requests_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'contacted'::character varying, 'completed'::character varying, 'cancelled'::character varying])::text[])))
);


--
-- Name: conversations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversations (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    customer_id uuid NOT NULL,
    title character varying(200),
    status character varying(30) DEFAULT 'active'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT conversations_status_check CHECK (((status)::text = ANY ((ARRAY['active'::character varying, 'closed'::character varying])::text[])))
);


--
-- Name: customer_code_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.customer_code_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: customers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    full_name character varying(150),
    phone character varying(30),
    email character varying(255),
    company_name character varying(200),
    organization_type character varying(100),
    job_title character varying(150),
    industry character varying(150),
    team_size character varying(50),
    interest character varying(200),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    customer_code character varying(20) DEFAULT ('DAAL-'::text || lpad((nextval('public.customer_code_seq'::regclass))::text, 6, '0'::text)),
    password_hash text,
    username character varying(40),
    user_id bigint NOT NULL,
    public_id character varying(16) GENERATED ALWAYS AS (('DAAL-'::text || lpad((user_id)::text, 11, '0'::text))) STORED,
    is_admin boolean DEFAULT false NOT NULL
);


--
-- Name: customers_user_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.customers ALTER COLUMN user_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.customers_user_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: daal_payment_destination; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.daal_payment_destination (
    singleton boolean DEFAULT true NOT NULL,
    card_number text NOT NULL,
    card_holder text NOT NULL,
    bank_name text DEFAULT ''::text NOT NULL,
    CONSTRAINT daal_payment_destination_bank_name_check CHECK ((char_length(bank_name) <= 100)),
    CONSTRAINT daal_payment_destination_card_holder_check CHECK (((char_length(card_holder) >= 1) AND (char_length(card_holder) <= 120))),
    CONSTRAINT daal_payment_destination_card_number_check CHECK ((card_number ~ '^[0-9]{16}$'::text)),
    CONSTRAINT daal_payment_destination_singleton_check CHECK (singleton)
);


--
-- Name: daal_payment_receipts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.daal_payment_receipts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    payment_id uuid NOT NULL,
    mime text NOT NULL,
    image_bytes bytea NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    decision text DEFAULT 'review'::text NOT NULL,
    note text DEFAULT ''::text NOT NULL,
    CONSTRAINT daal_payment_receipts_decision_check CHECK ((decision = ANY (ARRAY['review'::text, 'approved'::text, 'rejected'::text]))),
    CONSTRAINT daal_payment_receipts_image_bytes_check CHECK (((octet_length(image_bytes) >= 1) AND (octet_length(image_bytes) <= 5242880))),
    CONSTRAINT daal_payment_receipts_mime_check CHECK ((mime = ANY (ARRAY['image/jpeg'::text, 'image/png'::text, 'image/webp'::text])))
);


--
-- Name: daal_payment_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.daal_payment_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    customer_id uuid NOT NULL,
    title text NOT NULL,
    amount bigint NOT NULL,
    card_number text NOT NULL,
    card_holder text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    status text DEFAULT 'awaiting_payment'::text NOT NULL,
    note text DEFAULT ''::text NOT NULL,
    created_by text NOT NULL,
    reviewed_by text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    ticket_id uuid,
    bank_name text DEFAULT ''::text NOT NULL,
    service_status text DEFAULT 'pending'::text NOT NULL,
    verification_started_at timestamp with time zone,
    CONSTRAINT daal_payment_requests_amount_check CHECK (((amount >= 1) AND (amount <= '1000000000000'::bigint))),
    CONSTRAINT daal_payment_requests_card_holder_check CHECK (((char_length(card_holder) >= 1) AND (char_length(card_holder) <= 120))),
    CONSTRAINT daal_payment_requests_card_number_check CHECK ((card_number ~ '^[0-9]{16}$'::text)),
    CONSTRAINT daal_payment_requests_service_status_check CHECK ((service_status = ANY (ARRAY['pending'::text, 'provisioning'::text, 'delivered'::text]))),
    CONSTRAINT daal_payment_requests_status_check CHECK ((status = ANY (ARRAY['awaiting_payment'::text, 'review'::text, 'approved'::text, 'rejected'::text]))),
    CONSTRAINT daal_payment_requests_title_check CHECK (((char_length(title) >= 1) AND (char_length(title) <= 160)))
);


--
-- Name: daal_ticket_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.daal_ticket_messages (
    id bigint NOT NULL,
    ticket_id uuid NOT NULL,
    sender text NOT NULL,
    sender_name text NOT NULL,
    body text NOT NULL,
    nonce uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    read_at timestamp with time zone,
    file_name text,
    file_type text,
    file_bytes bytea,
    payment_id uuid,
    payment_event text,
    CONSTRAINT daal_ticket_messages_body_check CHECK ((char_length(body) <= 5000)),
    CONSTRAINT daal_ticket_messages_check CHECK ((((file_bytes IS NULL) AND (file_name IS NULL) AND (file_type IS NULL)) OR ((file_bytes IS NOT NULL) AND (file_name IS NOT NULL) AND (file_type IS NOT NULL) AND ((octet_length(file_bytes) >= 1) AND (octet_length(file_bytes) <= 5242880))))),
    CONSTRAINT daal_ticket_messages_check1 CHECK (((length(body) > 0) OR (file_bytes IS NOT NULL))),
    CONSTRAINT daal_ticket_messages_payment_event_check CHECK ((payment_event = ANY (ARRAY['request'::text, 'submitted'::text, 'verifying'::text, 'approved'::text, 'rejected'::text, 'provisioning'::text, 'delivered'::text]))),
    CONSTRAINT daal_ticket_messages_sender_check CHECK ((sender = ANY (ARRAY['admin'::text, 'customer'::text])))
);


--
-- Name: daal_ticket_messages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.daal_ticket_messages ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.daal_ticket_messages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: daal_ticket_seen; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.daal_ticket_seen (
    ticket_id uuid NOT NULL,
    seen_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.messages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    conversation_id uuid NOT NULL,
    sender character varying(20) NOT NULL,
    content text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT messages_sender_check CHECK (((sender)::text = ANY ((ARRAY['user'::character varying, 'assistant'::character varying, 'agent'::character varying, 'system'::character varying])::text[])))
);


--
-- Name: order_receipts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_receipts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    order_id uuid NOT NULL,
    file_name text NOT NULL,
    mime_type character varying(50) NOT NULL,
    file_data bytea NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    customer_id uuid NOT NULL,
    package_id uuid,
    status character varying(30) DEFAULT 'pending'::character varying NOT NULL,
    total_amount bigint,
    currency character varying(10) DEFAULT 'IRT'::character varying NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT orders_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'confirmed'::character varying, 'cancelled'::character varying, 'completed'::character varying])::text[]))),
    CONSTRAINT orders_total_amount_check CHECK ((total_amount >= 0))
);


--
-- Name: service_packages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.service_packages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(100) NOT NULL,
    monthly_price bigint NOT NULL,
    currency character varying(10) DEFAULT 'IRT'::character varying NOT NULL,
    description text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT service_packages_monthly_price_check CHECK ((monthly_price >= 0))
);


--
-- Name: support_ticket_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.support_ticket_messages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    ticket_id uuid NOT NULL,
    sender_id uuid NOT NULL,
    sender_role character varying(10) NOT NULL,
    message text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT support_ticket_messages_message_check CHECK (((char_length(message) >= 1) AND (char_length(message) <= 5000))),
    CONSTRAINT support_ticket_messages_sender_role_check CHECK (((sender_role)::text = ANY ((ARRAY['admin'::character varying, 'customer'::character varying])::text[])))
);


--
-- Name: support_tickets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.support_tickets (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    customer_id uuid NOT NULL,
    subject character varying(250) NOT NULL,
    description text NOT NULL,
    priority character varying(20) DEFAULT 'normal'::character varying NOT NULL,
    status character varying(30) DEFAULT 'open'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    ticket_number bigint NOT NULL,
    name character varying(100),
    contact character varying(120),
    topic character varying(20),
    message text,
    CONSTRAINT support_tickets_priority_check CHECK (((priority)::text = ANY ((ARRAY['low'::character varying, 'normal'::character varying, 'high'::character varying, 'urgent'::character varying])::text[]))),
    CONSTRAINT support_tickets_status_check CHECK (((status)::text = ANY ((ARRAY['open'::character varying, 'in_progress'::character varying, 'resolved'::character varying, 'closed'::character varying])::text[])))
);


--
-- Name: support_tickets_ticket_number_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.support_tickets ALTER COLUMN ticket_number ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.support_tickets_ticket_number_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: ticket_replies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ticket_replies (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    ticket_id uuid NOT NULL,
    sender character varying(20) NOT NULL,
    content text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ticket_replies_sender_check CHECK (((sender)::text = ANY ((ARRAY['customer'::character varying, 'agent'::character varying, 'system'::character varying])::text[])))
);


--
-- Name: admin_sessions admin_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_sessions
    ADD CONSTRAINT admin_sessions_pkey PRIMARY KEY (id);


--
-- Name: admin_users admin_users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_users
    ADD CONSTRAINT admin_users_pkey PRIMARY KEY (id);


--
-- Name: admin_users admin_users_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_users
    ADD CONSTRAINT admin_users_username_key UNIQUE (username);


--
-- Name: admins admins_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admins
    ADD CONSTRAINT admins_pkey PRIMARY KEY (id);


--
-- Name: admins admins_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admins
    ADD CONSTRAINT admins_username_key UNIQUE (username);


--
-- Name: consultation_requests consultation_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.consultation_requests
    ADD CONSTRAINT consultation_requests_pkey PRIMARY KEY (id);


--
-- Name: conversations conversations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_pkey PRIMARY KEY (id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (id);


--
-- Name: daal_payment_destination daal_payment_destination_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daal_payment_destination
    ADD CONSTRAINT daal_payment_destination_pkey PRIMARY KEY (singleton);


--
-- Name: daal_payment_receipts daal_payment_receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daal_payment_receipts
    ADD CONSTRAINT daal_payment_receipts_pkey PRIMARY KEY (id);


--
-- Name: daal_payment_requests daal_payment_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daal_payment_requests
    ADD CONSTRAINT daal_payment_requests_pkey PRIMARY KEY (id);


--
-- Name: daal_ticket_messages daal_ticket_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daal_ticket_messages
    ADD CONSTRAINT daal_ticket_messages_pkey PRIMARY KEY (id);


--
-- Name: daal_ticket_messages daal_ticket_messages_ticket_id_sender_nonce_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daal_ticket_messages
    ADD CONSTRAINT daal_ticket_messages_ticket_id_sender_nonce_key UNIQUE (ticket_id, sender, nonce);


--
-- Name: daal_ticket_seen daal_ticket_seen_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daal_ticket_seen
    ADD CONSTRAINT daal_ticket_seen_pkey PRIMARY KEY (ticket_id);


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id);


--
-- Name: order_receipts order_receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_receipts
    ADD CONSTRAINT order_receipts_pkey PRIMARY KEY (id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: service_packages service_packages_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_packages
    ADD CONSTRAINT service_packages_name_key UNIQUE (name);


--
-- Name: service_packages service_packages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_packages
    ADD CONSTRAINT service_packages_pkey PRIMARY KEY (id);


--
-- Name: support_ticket_messages support_ticket_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_ticket_messages
    ADD CONSTRAINT support_ticket_messages_pkey PRIMARY KEY (id);


--
-- Name: support_tickets support_tickets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_pkey PRIMARY KEY (id);


--
-- Name: ticket_replies ticket_replies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket_replies
    ADD CONSTRAINT ticket_replies_pkey PRIMARY KEY (id);


--
-- Name: customers_code_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX customers_code_unique ON public.customers USING btree (customer_code);


--
-- Name: customers_public_id_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX customers_public_id_unique ON public.customers USING btree (public_id);


--
-- Name: customers_user_id_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX customers_user_id_unique ON public.customers USING btree (user_id);


--
-- Name: customers_username_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX customers_username_unique ON public.customers USING btree (lower((username)::text)) WHERE (username IS NOT NULL);


--
-- Name: daal_one_pending_payment_per_ticket; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX daal_one_pending_payment_per_ticket ON public.daal_payment_requests USING btree (ticket_id) WHERE ((ticket_id IS NOT NULL) AND (status = ANY (ARRAY['awaiting_payment'::text, 'review'::text, 'rejected'::text])));


--
-- Name: daal_payment_ticket_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX daal_payment_ticket_idx ON public.daal_payment_requests USING btree (ticket_id);


--
-- Name: daal_payments_customer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX daal_payments_customer ON public.daal_payment_requests USING btree (customer_id, created_at DESC);


--
-- Name: daal_receipts_payment; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX daal_receipts_payment ON public.daal_payment_receipts USING btree (payment_id, created_at DESC);


--
-- Name: daal_ticket_messages_thread; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX daal_ticket_messages_thread ON public.daal_ticket_messages USING btree (ticket_id, id);


--
-- Name: daal_ticket_messages_unread; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX daal_ticket_messages_unread ON public.daal_ticket_messages USING btree (ticket_id, sender) WHERE (read_at IS NULL);


--
-- Name: idx_admin_sessions_admin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_admin_sessions_admin ON public.admin_sessions USING btree (admin_id);


--
-- Name: idx_conversations_customer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conversations_customer ON public.conversations USING btree (customer_id);


--
-- Name: idx_customers_phone; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_customers_phone ON public.customers USING btree (phone);


--
-- Name: idx_messages_conversation; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_messages_conversation ON public.messages USING btree (conversation_id, created_at);


--
-- Name: idx_orders_customer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_customer ON public.orders USING btree (customer_id);


--
-- Name: idx_orders_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_status ON public.orders USING btree (status);


--
-- Name: idx_receipts_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_receipts_order ON public.order_receipts USING btree (order_id);


--
-- Name: idx_support_tickets_customer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_tickets_customer ON public.support_tickets USING btree (customer_id, created_at DESC);


--
-- Name: idx_support_tickets_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_tickets_status ON public.support_tickets USING btree (status, created_at DESC);


--
-- Name: idx_support_tickets_ticket_number; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_support_tickets_ticket_number ON public.support_tickets USING btree (ticket_number);


--
-- Name: idx_ticket_messages; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ticket_messages ON public.support_ticket_messages USING btree (ticket_id, created_at);


--
-- Name: idx_tickets_customer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tickets_customer ON public.support_tickets USING btree (customer_id);


--
-- Name: conversations trg_conversations_updated; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_conversations_updated BEFORE UPDATE ON public.conversations FOR EACH ROW EXECUTE FUNCTION public.update_modified_at();


--
-- Name: customers trg_customers_updated; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_customers_updated BEFORE UPDATE ON public.customers FOR EACH ROW EXECUTE FUNCTION public.update_modified_at();


--
-- Name: orders trg_orders_updated; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_orders_updated BEFORE UPDATE ON public.orders FOR EACH ROW EXECUTE FUNCTION public.update_modified_at();


--
-- Name: support_tickets trg_tickets_updated; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_tickets_updated BEFORE UPDATE ON public.support_tickets FOR EACH ROW EXECUTE FUNCTION public.update_modified_at();


--
-- Name: admin_sessions admin_sessions_admin_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_sessions
    ADD CONSTRAINT admin_sessions_admin_id_fkey FOREIGN KEY (admin_id) REFERENCES public.admins(id) ON DELETE CASCADE;


--
-- Name: consultation_requests consultation_requests_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.consultation_requests
    ADD CONSTRAINT consultation_requests_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: conversations conversations_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id) ON DELETE CASCADE;


--
-- Name: daal_payment_receipts daal_payment_receipts_payment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daal_payment_receipts
    ADD CONSTRAINT daal_payment_receipts_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES public.daal_payment_requests(id);


--
-- Name: daal_payment_requests daal_payment_requests_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daal_payment_requests
    ADD CONSTRAINT daal_payment_requests_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: daal_payment_requests daal_payment_requests_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daal_payment_requests
    ADD CONSTRAINT daal_payment_requests_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.support_tickets(id);


--
-- Name: daal_ticket_messages daal_ticket_messages_payment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daal_ticket_messages
    ADD CONSTRAINT daal_ticket_messages_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES public.daal_payment_requests(id);


--
-- Name: daal_ticket_messages daal_ticket_messages_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daal_ticket_messages
    ADD CONSTRAINT daal_ticket_messages_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.support_tickets(id) ON DELETE CASCADE;


--
-- Name: daal_ticket_seen daal_ticket_seen_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daal_ticket_seen
    ADD CONSTRAINT daal_ticket_seen_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.support_tickets(id) ON DELETE CASCADE;


--
-- Name: messages messages_conversation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_conversation_id_fkey FOREIGN KEY (conversation_id) REFERENCES public.conversations(id) ON DELETE CASCADE;


--
-- Name: order_receipts order_receipts_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_receipts
    ADD CONSTRAINT order_receipts_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- Name: orders orders_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: orders orders_package_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_package_id_fkey FOREIGN KEY (package_id) REFERENCES public.service_packages(id);


--
-- Name: support_ticket_messages support_ticket_messages_sender_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_ticket_messages
    ADD CONSTRAINT support_ticket_messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES public.customers(id);


--
-- Name: support_ticket_messages support_ticket_messages_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_ticket_messages
    ADD CONSTRAINT support_ticket_messages_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.support_tickets(id);


--
-- Name: support_tickets support_tickets_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: ticket_replies ticket_replies_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket_replies
    ADD CONSTRAINT ticket_replies_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.support_tickets(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict dL2Ct6lWfbkXJij1FMsj3qWMbc4TAcYL9qUG9Fi192mJhZf4or260n0ZaOk71qe

