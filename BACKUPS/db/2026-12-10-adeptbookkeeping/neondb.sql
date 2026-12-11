--
-- PostgreSQL database dump
--

\restrict Eis5ypEFZX9r22ZpbtTNtW8UhViFwAvPo4orZfebuPnCCPclXyZpbVMtWMkJiQL

-- Dumped from database version 18.7 (1a43115)
-- Dumped by pg_dump version 19.0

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
-- Name: neon_auth; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA neon_auth;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: account; Type: TABLE; Schema: neon_auth; Owner: -
--

CREATE TABLE neon_auth.account (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    "accountId" text NOT NULL,
    "providerId" text NOT NULL,
    "userId" uuid NOT NULL,
    "accessToken" text,
    "refreshToken" text,
    "idToken" text,
    "accessTokenExpiresAt" timestamp with time zone,
    "refreshTokenExpiresAt" timestamp with time zone,
    scope text,
    password text,
    "createdAt" timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp with time zone NOT NULL
);


--
-- Name: invitation; Type: TABLE; Schema: neon_auth; Owner: -
--

CREATE TABLE neon_auth.invitation (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    "organizationId" uuid NOT NULL,
    email text NOT NULL,
    role text,
    status text NOT NULL,
    "expiresAt" timestamp with time zone NOT NULL,
    "createdAt" timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "inviterId" uuid NOT NULL
);


--
-- Name: jwks; Type: TABLE; Schema: neon_auth; Owner: -
--

CREATE TABLE neon_auth.jwks (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    "publicKey" text NOT NULL,
    "privateKey" text NOT NULL,
    "createdAt" timestamp with time zone NOT NULL,
    "expiresAt" timestamp with time zone,
    alg text,
    crv text
);


--
-- Name: member; Type: TABLE; Schema: neon_auth; Owner: -
--

CREATE TABLE neon_auth.member (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    "organizationId" uuid NOT NULL,
    "userId" uuid NOT NULL,
    role text NOT NULL,
    "createdAt" timestamp with time zone NOT NULL
);


--
-- Name: organization; Type: TABLE; Schema: neon_auth; Owner: -
--

CREATE TABLE neon_auth.organization (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    slug text NOT NULL,
    logo text,
    "createdAt" timestamp with time zone NOT NULL,
    metadata text
);


--
-- Name: project_config; Type: TABLE; Schema: neon_auth; Owner: -
--

CREATE TABLE neon_auth.project_config (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    endpoint_id text NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    trusted_origins jsonb NOT NULL,
    social_providers jsonb NOT NULL,
    email_provider jsonb,
    email_and_password jsonb,
    allow_localhost boolean NOT NULL,
    plugin_configs jsonb,
    webhook_config jsonb,
    auth_logs_export_enabled boolean
);


--
-- Name: session; Type: TABLE; Schema: neon_auth; Owner: -
--

CREATE TABLE neon_auth.session (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    "expiresAt" timestamp with time zone NOT NULL,
    token text NOT NULL,
    "createdAt" timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp with time zone NOT NULL,
    "ipAddress" text,
    "userAgent" text,
    "userId" uuid NOT NULL,
    "impersonatedBy" text,
    "activeOrganizationId" text
);


--
-- Name: user; Type: TABLE; Schema: neon_auth; Owner: -
--

CREATE TABLE neon_auth."user" (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    email text NOT NULL,
    "emailVerified" boolean NOT NULL,
    image text,
    "createdAt" timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    role text,
    banned boolean,
    "banReason" text,
    "banExpires" timestamp with time zone
);


--
-- Name: verification; Type: TABLE; Schema: neon_auth; Owner: -
--

CREATE TABLE neon_auth.verification (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    identifier text NOT NULL,
    value text NOT NULL,
    "expiresAt" timestamp with time zone NOT NULL,
    "createdAt" timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: account_verifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.account_verifications (
    user_id text NOT NULL,
    email text NOT NULL,
    code_hash text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    sent_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: appointments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.appointments (
    id text NOT NULL,
    client_id text,
    lead_id text,
    name text NOT NULL,
    email text NOT NULL,
    topic text NOT NULL,
    date date NOT NULL,
    "time" text NOT NULL,
    meeting_url text NOT NULL,
    status text DEFAULT 'scheduled'::text NOT NULL,
    summary text,
    notes text,
    cal_uid text,
    start_at timestamp with time zone,
    duration integer
);


--
-- Name: checklist_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.checklist_items (
    id text NOT NULL,
    client_id text NOT NULL,
    title text NOT NULL,
    "position" integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: checklist_marks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.checklist_marks (
    item_id text NOT NULL,
    month text NOT NULL,
    done_at timestamp with time zone DEFAULT now() NOT NULL,
    done_by text DEFAULT 'client'::text NOT NULL
);


--
-- Name: click_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.click_events (
    id text NOT NULL,
    at timestamp without time zone DEFAULT now() NOT NULL,
    page text NOT NULL,
    cta text NOT NULL,
    referrer text DEFAULT ''::text NOT NULL,
    device text DEFAULT ''::text NOT NULL,
    city text DEFAULT ''::text NOT NULL,
    lead_id text
);


--
-- Name: clients; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients (
    id text NOT NULL,
    name text NOT NULL,
    company text DEFAULT ''::text NOT NULL,
    email text NOT NULL,
    phone text DEFAULT ''::text NOT NULL,
    type text NOT NULL,
    since date DEFAULT CURRENT_DATE NOT NULL,
    portal_user_id text
);


--
-- Name: documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.documents (
    id text NOT NULL,
    client_id text NOT NULL,
    name text NOT NULL,
    kind text NOT NULL,
    category text NOT NULL,
    size text NOT NULL,
    uploaded_at date DEFAULT CURRENT_DATE NOT NULL,
    storage_key text
);


--
-- Name: email_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_log (
    id bigint NOT NULL,
    kind text NOT NULL,
    to_email text NOT NULL,
    subject text NOT NULL,
    status text NOT NULL,
    error text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: email_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: email_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_log_id_seq OWNED BY public.email_log.id;


--
-- Name: follow_ups; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.follow_ups (
    id text NOT NULL,
    lead_id text NOT NULL,
    channel text NOT NULL,
    subject text NOT NULL,
    scheduled_for timestamp without time zone NOT NULL,
    status text DEFAULT 'queued'::text NOT NULL,
    body text DEFAULT ''::text NOT NULL,
    sent_at timestamp with time zone,
    error text
);


--
-- Name: forms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.forms (
    id text NOT NULL,
    client_id text NOT NULL,
    title text NOT NULL,
    due date NOT NULL,
    status text DEFAULT 'outstanding'::text NOT NULL
);


--
-- Name: jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.jobs (
    id text NOT NULL,
    client_id text NOT NULL,
    title text NOT NULL,
    status text DEFAULT 'queued'::text NOT NULL,
    completed_at date,
    review_status text DEFAULT 'idle'::text NOT NULL,
    reminders integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: leads; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.leads (
    id text NOT NULL,
    name text NOT NULL,
    email text NOT NULL,
    phone text DEFAULT ''::text NOT NULL,
    company text DEFAULT ''::text NOT NULL,
    source text DEFAULT 'Website'::text NOT NULL,
    interest text DEFAULT ''::text NOT NULL,
    status text DEFAULT 'new'::text NOT NULL,
    last_click text DEFAULT ''::text NOT NULL,
    page text DEFAULT '/'::text NOT NULL,
    utm text DEFAULT ''::text NOT NULL,
    notes text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.messages (
    id text NOT NULL,
    client_id text NOT NULL,
    author text NOT NULL,
    body text NOT NULL,
    at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: portal_invites; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.portal_invites (
    id text NOT NULL,
    client_id text NOT NULL,
    email text NOT NULL,
    token_hash text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    revoked_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: proposals; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.proposals (
    id text NOT NULL,
    client_id text,
    lead_id text,
    title text NOT NULL,
    amount text NOT NULL,
    status text DEFAULT 'draft'::text NOT NULL,
    sent_at date,
    accepted_at date,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    details jsonb DEFAULT '{}'::jsonb NOT NULL,
    token_hash text,
    viewed_at timestamp with time zone,
    decision_note text,
    decided_at timestamp with time zone,
    signed_name text,
    signed_at timestamp with time zone,
    signed_ip text,
    signed_agent text,
    document_key text
);


--
-- Name: site_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.site_settings (
    key text NOT NULL,
    value jsonb NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: staff_emails; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.staff_emails (
    id text NOT NULL,
    batch_id text NOT NULL,
    client_id text,
    lead_id text,
    to_name text NOT NULL,
    to_email text NOT NULL,
    subject text NOT NULL,
    html text NOT NULL,
    status text NOT NULL,
    error text,
    sent_by text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: tax_deadlines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tax_deadlines (
    id integer NOT NULL,
    "position" integer DEFAULT 0 NOT NULL,
    title text NOT NULL,
    lines text[] DEFAULT '{}'::text[] NOT NULL
);


--
-- Name: tax_deadlines_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tax_deadlines_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tax_deadlines_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tax_deadlines_id_seq OWNED BY public.tax_deadlines.id;


--
-- Name: tax_returns; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tax_returns (
    id text NOT NULL,
    client_id text NOT NULL,
    tax_year integer NOT NULL,
    status text DEFAULT 'draft'::text NOT NULL,
    current_step integer DEFAULT 0 NOT NULL,
    data text NOT NULL,
    submitted_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    completed_emailed_at timestamp with time zone
);


--
-- Name: testimonials; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.testimonials (
    id text NOT NULL,
    name text NOT NULL,
    role text DEFAULT ''::text NOT NULL,
    quote text NOT NULL,
    featured boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: email_log id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_log ALTER COLUMN id SET DEFAULT nextval('public.email_log_id_seq'::regclass);


--
-- Name: tax_deadlines id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tax_deadlines ALTER COLUMN id SET DEFAULT nextval('public.tax_deadlines_id_seq'::regclass);


--
-- Data for Name: account; Type: TABLE DATA; Schema: neon_auth; Owner: -
--

COPY neon_auth.account (id, "accountId", "providerId", "userId", "accessToken", "refreshToken", "idToken", "accessTokenExpiresAt", "refreshTokenExpiresAt", scope, password, "createdAt", "updatedAt") FROM stdin;
fbb5b6d3-ef31-468e-b685-f3ff35038a9c	164e89c8-e889-45ce-b4d4-d3524145e26b	credential	164e89c8-e889-45ce-b4d4-d3524145e26b	\N	\N	\N	\N	\N	\N	56d2f9eff2ddfa21c371d6421ee905c1:fabde0abfad562bc9a1136cc65e9b42599c88a6ffbf70b1ac0a56a6497c4ff32fff5206efce72d51afa6f6b86381be1be11319de7535c2ad5349e3bad5c4e9b6	2026-11-21 15:37:43.03+00	2026-11-21 15:37:43.03+00
d3fe885f-d10f-4984-b6de-e3b85bc20546	7356eaf6-6da4-4e40-adf1-19a5c871b01f	credential	7356eaf6-6da4-4e40-adf1-19a5c871b01f	\N	\N	\N	\N	\N	\N	dbb9a1c53e8e7e3647b17321b180dbeb:587e38cb3052b5e97a6e9ed427f1b542c35855cd0091bf9e5cb64fc0348afe4fbcdfe2536d2217d3e025846c1430e28b04a315f844881a5cd873694a04e319ba	2026-11-21 16:12:07.707+00	2026-11-21 16:12:07.707+00
59f2ccba-d258-4b26-bb1a-4db4966de14b	58842d34-60f3-45df-85b8-c471ab3408f3	credential	58842d34-60f3-45df-85b8-c471ab3408f3	\N	\N	\N	\N	\N	\N	7fcf171abe19b1491ccbde8cbc864044:2efcf235ee2a01d7ea1fa513da4a079f02436dd55755b6882baa43e07bc77ba5feb2648650fb161305c6935c6a4c30fa3aba2138ce310c001669cb23446ab91f	2026-11-21 17:52:35.204+00	2026-11-21 17:52:35.204+00
dc34ad34-64d7-4a1b-a499-dbe33205820c	05dfbf6d-ae35-43c5-8433-6506a1e608ad	credential	05dfbf6d-ae35-43c5-8433-6506a1e608ad	\N	\N	\N	\N	\N	\N	58667fcd94f310fa22c6a75c43bce596:6673768c22b01c66bef9844518ea37dba10d3a933788eba945d5e7668b24f30ba1bb2e02906cc2ad484352bd831dfbadad019142dff528e6c00e757938ed60d8	2026-11-22 21:10:29.849+00	2026-11-22 21:10:29.849+00
\.


--
-- Data for Name: invitation; Type: TABLE DATA; Schema: neon_auth; Owner: -
--

COPY neon_auth.invitation (id, "organizationId", email, role, status, "expiresAt", "createdAt", "inviterId") FROM stdin;
\.


--
-- Data for Name: jwks; Type: TABLE DATA; Schema: neon_auth; Owner: -
--

COPY neon_auth.jwks (id, "publicKey", "privateKey", "createdAt", "expiresAt", alg, crv) FROM stdin;
705b9346-acd5-4c3d-862e-bcfdd3ac012b	{"kty":"OKP","crv":"Ed25519","x":"oxNG2AR9mSJoArC9iTckqaeSSFw_05d8IS6MTqaz67E"}	"b2af7a74e0fe0787fbe0b5c46d4a4af9f9bc885a85cb051187073883fd2a8e00ecc11be91f7019627c4ce40a368d2f0db1dd0b1b255aee22c9d0d83ebae049c902a7713adb80ecf2fd3d2828aecf4f16fa37451b6219a11b4821a80a29fa944d9faec554a7fe7e541c740ad6f80443a47901de064b88e874afdae624fa101dd50b1c8bf6c0a01ee58c9487864353fc84d27adf9321b8bafe02e7d73eaa054e06201142a092ac6e80b6"	2026-11-21 14:50:01.56+00	\N	EdDSA	Ed25519
\.


--
-- Data for Name: member; Type: TABLE DATA; Schema: neon_auth; Owner: -
--

COPY neon_auth.member (id, "organizationId", "userId", role, "createdAt") FROM stdin;
\.


--
-- Data for Name: organization; Type: TABLE DATA; Schema: neon_auth; Owner: -
--

COPY neon_auth.organization (id, name, slug, logo, "createdAt", metadata) FROM stdin;
\.


--
-- Data for Name: project_config; Type: TABLE DATA; Schema: neon_auth; Owner: -
--

COPY neon_auth.project_config (id, name, endpoint_id, created_at, updated_at, trusted_origins, social_providers, email_provider, email_and_password, allow_localhost, plugin_configs, webhook_config, auth_logs_export_enabled) FROM stdin;
21d5af48-3c38-4eb6-bdf3-d5d40bd69428	adeptbookkeeping	ep-wild-hat-bdo0li06	2026-11-21 14:34:39.693+00	2026-11-21 14:34:39.693+00	[{"domain": "https://adept-ochre.vercel.app"}, {"domain": "https://www.adeptbookkeepingservices.com"}, {"domain": "https://adeptbookkeepingservices.com"}]	[{"id": "google", "isShared": true}]	{"type": "shared"}	{"enabled": true, "disableSignUp": false, "emailVerificationMethod": "otp", "requireEmailVerification": false, "autoSignInAfterVerification": true, "revokeSessionsOnPasswordReset": false, "sendVerificationEmailOnSignIn": false, "sendVerificationEmailOnSignUp": false}	t	{"magicLink": {"config": {"expiresIn": 5, "disableSignUp": false}, "enabled": false}, "phoneNumber": {"config": {"otp_expires_in": 300}, "enabled": false}, "organization": {"config": {"creatorRole": "owner", "membershipLimit": 100, "organizationLimit": 10, "sendInvitationEmail": false}, "enabled": true}, "oauthProvider": {"config": {"mcp": {"resource": "", "dynamicRegistration": false, "clientIdMetadataDocuments": true}, "loginPage": "", "resources": [], "consentPage": ""}, "enabled": false}}	{"enabled": false, "enabledEvents": [], "timeoutSeconds": 5}	f
\.


--
-- Data for Name: session; Type: TABLE DATA; Schema: neon_auth; Owner: -
--

COPY neon_auth.session (id, "expiresAt", token, "createdAt", "updatedAt", "ipAddress", "userAgent", "userId", "impersonatedBy", "activeOrganizationId") FROM stdin;
0d8ac496-2d9c-4e00-81dc-0c0ea2282bd4	2026-12-01 01:15:42.401+00	AutXDKvspgI3CamDwVr5jJUOlgxhIkFW	2026-11-24 01:15:42.401+00	2026-11-24 01:15:42.401+00	3.94.119.142	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36 Edg/157.0.0.0	05dfbf6d-ae35-43c5-8433-6506a1e608ad	\N	\N
1dbaeab5-c23a-48af-ab77-f940155fbb53	2026-11-29 21:34:13.412+00	NrbPiH5D4UAILWMD2UFtglARrc3dniFV	2026-11-22 21:34:13.413+00	2026-11-22 21:34:13.413+00	34.203.10.77	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	7356eaf6-6da4-4e40-adf1-19a5c871b01f	\N	\N
dfc05113-4ea5-441a-abd5-a4ee50987544	2026-12-01 02:24:53.547+00	Y6m7dzC3FrR5udb35yHMIMSrzftJSdc8	2026-11-24 02:24:53.547+00	2026-11-24 02:24:53.547+00	44.204.250.190	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36 Edg/157.0.0.0	58842d34-60f3-45df-85b8-c471ab3408f3	\N	\N
ce6e7772-1333-4ddb-bba9-5620d242130c	2026-12-01 02:47:26.75+00	qnRqUq9eak1DiMch6jMvOTDWfq2RZ9gn	2026-11-24 02:47:26.75+00	2026-11-24 02:47:26.75+00	44.210.236.62	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	164e89c8-e889-45ce-b4d4-d3524145e26b	\N	\N
d2bf75a2-cc63-4e88-af1d-767dd6bf97e9	2026-12-09 20:13:31.745+00	tWLvQam4mdqdHaBaCb9BKPuSLInuikrg	2026-12-02 20:13:31.745+00	2026-12-02 20:13:31.745+00	3.236.105.101	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	164e89c8-e889-45ce-b4d4-d3524145e26b	\N	\N
fceaf968-0401-45d1-a82d-5e91bab3665b	2026-12-15 08:38:32.167+00	frPzi2LiM7JK37qfFCkMOwhlS5JEAgwo	2026-12-02 20:05:43.046+00	2026-12-08 08:38:32.167+00	54.163.214.155	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	58842d34-60f3-45df-85b8-c471ab3408f3	\N	\N
cebd305e-9b3e-46ad-894e-c5459e8d0eda	2026-12-17 23:02:18.433+00	iIoS4GwvPkldDiWsW3My3gCusTYOUIi0	2026-12-10 23:02:18.433+00	2026-12-10 23:02:18.433+00	3.236.29.234	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	05dfbf6d-ae35-43c5-8433-6506a1e608ad	\N	\N
\.


--
-- Data for Name: user; Type: TABLE DATA; Schema: neon_auth; Owner: -
--

COPY neon_auth."user" (id, name, email, "emailVerified", image, "createdAt", "updatedAt", role, banned, "banReason", "banExpires") FROM stdin;
164e89c8-e889-45ce-b4d4-d3524145e26b	Eniola Olorunjuwon	exclusivemarv@gmail.com	t	\N	2026-11-21 15:37:43.027+00	2026-11-21 15:38:05.301887+00	admin	f	\N	\N
7356eaf6-6da4-4e40-adf1-19a5c871b01f	Eniola marv	yunqmarv@gmail.com	t	\N	2026-11-21 16:12:07.705+00	2026-11-21 16:12:07.705+00	user	f	\N	\N
58842d34-60f3-45df-85b8-c471ab3408f3	Yemisi Ehineni	hello@adeptbookkeepingservices.com	t	\N	2026-11-21 17:52:35.2+00	2026-11-21 17:53:03.32029+00	admin	f	\N	\N
05dfbf6d-ae35-43c5-8433-6506a1e608ad	Yem	yemrising@gmail.com	t	\N	2026-11-22 21:10:29.848+00	2026-11-22 21:11:27.643155+00	user	f	\N	\N
\.


--
-- Data for Name: verification; Type: TABLE DATA; Schema: neon_auth; Owner: -
--

COPY neon_auth.verification (id, identifier, value, "expiresAt", "createdAt", "updatedAt") FROM stdin;
\.


--
-- Data for Name: account_verifications; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.account_verifications (user_id, email, code_hash, expires_at, attempts, sent_at) FROM stdin;
\.


--
-- Data for Name: appointments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.appointments (id, client_id, lead_id, name, email, topic, date, "time", meeting_url, status, summary, notes, cal_uid, start_at, duration) FROM stdin;
\.


--
-- Data for Name: checklist_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.checklist_items (id, client_id, title, "position", created_at) FROM stdin;
chk_4509e48a0f7470ffb6	cli_7356eaf66da44e40adf119a5	Upload bank statements	1	2026-11-23 13:53:51.220181+00
chk_2d1c6877fa962f0a6f	cli_7356eaf66da44e40adf119a5	Upload credit card statements	2	2026-11-23 13:53:51.220181+00
chk_05ec729f1ddd593f08	cli_7356eaf66da44e40adf119a5	Upload sales invoices	3	2026-11-23 13:53:51.220181+00
chk_3c808508d6aed82c31	cli_7356eaf66da44e40adf119a5	Upload bills and expense receipts	4	2026-11-23 13:53:51.220181+00
chk_c564ebadcf5ebb94cf	cli_7356eaf66da44e40adf119a5	Send payroll changes (new hires, raises, leavers)	5	2026-11-23 13:53:51.220181+00
chk_c40ea89056c8f7dd5d	cli_1796333082667	Upload bank statements	1	2026-12-03 21:25:54.446051+00
chk_db41a01459fa288d57	cli_1796333082667	Upload credit card statements	2	2026-12-03 21:25:54.446051+00
chk_cecb5303bcf537f279	cli_1796333082667	Upload sales invoices	3	2026-12-03 21:25:54.446051+00
chk_b013da4d88b4cdf132	cli_1796333082667	Upload bills and expense receipts	4	2026-12-03 21:25:54.446051+00
chk_577ab5da07acd9af42	cli_1796333082667	Send payroll changes (new hires, raises, leavers)	5	2026-12-03 21:25:54.446051+00
chk_f2ba201a0df83affea	cli_1796333082667	Categorize transactions	6	2026-12-03 21:26:49.463287+00
chk_b103428ad404bab638	cli_1796333082667	Create Invoices	7	2026-12-03 21:27:08.00909+00
chk_12e826752896ce2a9f	cli_1796333082667	Run Payroll	8	2026-12-03 21:27:19.302169+00
chk_dbf5f5a85212a40964	cli_1796333082667	Reconcile Account	9	2026-12-03 21:27:39.337606+00
chk_9a8d8094c6028487dd	cli_1796333082667	File Provincial Sales Tax	10	2026-12-03 21:28:02.464343+00
chk_35af528fbd7729de94	cli_1796334599162	Upload bank statements	1	2026-12-03 21:50:12.989525+00
chk_9589ded47be84eed8c	cli_1796334599162	Upload credit card statements	2	2026-12-03 21:50:12.989525+00
chk_95a3d1615a9569ed93	cli_1796334599162	Upload sales invoices	3	2026-12-03 21:50:12.989525+00
chk_7ab480bbe39659505f	cli_1796334599162	Upload bills and expense receipts	4	2026-12-03 21:50:12.989525+00
chk_93c7c2b45c224fd4f2	cli_1796334599162	Send payroll changes (new hires, raises, leavers)	5	2026-12-03 21:50:12.989525+00
\.


--
-- Data for Name: checklist_marks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.checklist_marks (item_id, month, done_at, done_by) FROM stdin;
chk_4509e48a0f7470ffb6	2026-11	2026-11-23 14:19:40.176203+00	client
chk_2d1c6877fa962f0a6f	2026-11	2026-11-23 14:19:41.608051+00	client
chk_05ec729f1ddd593f08	2026-11	2026-11-23 14:19:42.233686+00	client
chk_3c808508d6aed82c31	2026-11	2026-11-23 14:19:43.238698+00	client
chk_c564ebadcf5ebb94cf	2026-11	2026-11-23 14:19:44.366223+00	client
\.


--
-- Data for Name: click_events; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.click_events (id, at, page, cta, referrer, device, city, lead_id) FROM stdin;
ck_1795378116783_qobu	2026-11-22 20:10:20.185971	/book	Banner · Book	adept-ochre.vercel.app	iPhone / iPad	Calgary	\N
ck_1795380104358_dwos	2026-11-22 20:41:46.510632	/	Logo	adept-ochre.vercel.app	Android	Calgary	\N
ck_1795384045626_dlgo	2026-11-22 20:48:16.987261	/	Logo	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795288100739_imp9	2026-11-21 18:09:03.198616	/tax/filing-request	Hero · Filing request	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795288110149_fudc	2026-11-21 18:09:12.423445	/about	About	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795288129770_8jgu	2026-11-21 18:09:32.074634	/about	About	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795288136970_614b	2026-11-21 18:09:39.22814	/	Logo	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795288848669_02xv	2026-11-21 18:21:30.869756	/tax/filing-request	Hero · Filing request	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795288893755_vwu5	2026-11-21 18:22:16.134727	/about	About	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795288898522_rblc	2026-11-21 18:22:20.778318	/	Logo	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795289051811_9ufz	2026-11-21 18:24:54.006664	/book	Header · Book a consultation	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795289459800_jidp	2026-11-21 18:31:42.039119	/	Logo	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795289476488_wzlt	2026-11-21 18:31:58.805205	/	Logo	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795289911154_fjo9	2026-11-21 18:39:13.388973	/bookkeeping	Bookkeeping	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795290062141_noz0	2026-11-21 18:41:44.494882	/tax/individual	Individual tax returns	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795290077332_9iot	2026-11-21 18:41:59.646636	/tax/sole-proprietor	Sole proprietor returns	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795290092881_byuc	2026-11-21 18:42:15.072374	/tax/corporation	Corporation tax returns	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795290110713_w9t1	2026-11-21 18:42:33.018726	/payroll	Payroll	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795290179366_3g12	2026-11-21 18:43:42.058772	/payroll	Payroll	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795290181475_edbd	2026-11-21 18:43:43.80632	/contact	Contact	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795285255755_ebsp	2026-11-21 18:20:57.441939	/book	Header · Book a consultation	adept-ochre.vercel.app	Chrome	Calgary	\N
ck_1795285260458_hgkq	2026-11-21 18:21:00.784245	/tax/individual	Individual tax returns	adept-ochre.vercel.app	Chrome	Calgary	\N
ck_1795285300404_wwv6	2026-11-21 18:21:40.713054	/tax/filing-request	Tax filing request	adept-ochre.vercel.app	Chrome	Calgary	\N
ck_1795285364115_wo52	2026-11-21 18:22:44.438025	/payroll	Payroll	adept-ochre.vercel.app	Chrome	Calgary	\N
ck_1795285369399_0xwt	2026-11-21 18:22:49.669756	/contact	Contact	adept-ochre.vercel.app	Chrome	Calgary	\N
ck_1795285388545_o2iq	2026-11-21 18:23:08.86494	/about	About	adept-ochre.vercel.app	Chrome	Calgary	\N
ck_1795341467819_yu5z	2026-11-22 09:57:48.564607	/contact	Contact	localhost	Chrome	Unknown	\N
ck_1795380511129_ipr3	2026-11-22 20:48:31.425507	/book	Hero · Book a consultation	adept-ochre.vercel.app	Android	Calgary	\N
ck_1795380512497_vwvc	2026-11-22 20:48:33.988254	/contact	Contact	localhost	Chrome	Unknown	\N
ck_1795380518101_1aaf	2026-11-22 20:48:38.446316	/	Logo	adept-ochre.vercel.app	Android	Calgary	\N
ck_1795380526313_s428	2026-11-22 20:48:46.573088	/book	Hero · Book a consultation	adept-ochre.vercel.app	Android	Calgary	\N
ck_1795380542544_5feo	2026-11-22 20:49:02.977165	/	Logo	adept-ochre.vercel.app	Android	Calgary	\N
ck_1795384566299_0wsq	2026-11-22 20:56:49.530554	/testimonials	Home · All testimonials	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795381034213_6igs	2026-11-22 20:57:14.567897	/tax/filing-request	Hero · Filing request	adept-ochre.vercel.app	iPhone / iPad	Regina	\N
ck_1795416634808_aa38	2026-11-23 05:51:17.433523	/contact	Contact	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795418517289_ept3	2026-11-23 07:21:57.689433	/about	About	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795418518134_f8l4	2026-11-23 07:21:58.463749	/	Logo	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795470764754_ewbm	2026-11-23 20:53:07.753861	/about	About	www.adeptbookkeepingservices.com	Chrome	Chestermere	\N
ck_1795480982554_y23s	2026-11-23 23:43:45.561565	/	Logo	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795481100112_e0ze	2026-11-23 23:45:43.054508	/bookkeeping	Banner · Bookkeeping	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795481414355_9rbo	2026-11-23 23:50:57.988871	/tax/filing-request	Tax index · Filing request	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795481509698_rmmy	2026-11-23 23:52:32.519476	/tax/filing-request	Tax index · Filing request	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795481615998_jetd	2026-11-23 23:54:18.753575	/tax/individual	Individual tax returns	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795481687640_dc1g	2026-11-23 23:55:30.383091	/tax/individual	Individual Tax Returns	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795486057821_r8wz	2026-11-24 01:08:20.877856	/tax/filing-request	Tax index · Filing request	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795486085920_as38	2026-11-24 01:08:48.700657	/tax/individual	Individual tax returns	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795486342252_1qp9	2026-11-24 01:13:05.25565	/tax/sole-proprietor	Sole Proprietor Tax Returns	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795486394884_n97y	2026-11-24 01:13:57.678435	/tax/corporation	Corporation Tax Returns	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795486426530_sjra	2026-11-24 01:14:29.450358	/tax/filing-request	Tax Filing Request	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795486581001_m7tr	2026-11-24 01:17:04.066688	/tax/individual	Individual Tax Returns	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795483667971_iwhr	2026-11-24 01:27:49.527303	/tax/filing-request	Tax Filing Request	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795483683877_wlf0	2026-11-24 01:28:04.255239	/tax/planning	Tax Planning	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795483699164_fit5	2026-11-24 01:28:19.567007	/bookkeeping	Bookkeeping	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795483699594_1u0h	2026-11-24 01:28:19.901393	/bookkeeping	Bookkeeping	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795483712197_n8rz	2026-11-24 01:28:32.476176	/tax/individual	Individual Tax Returns	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795483754870_emlf	2026-11-24 01:29:15.168741	/tax/filing-request	Tax Filing Request	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795483764829_natk	2026-11-24 01:29:25.021308	/tax/individual	Individual Tax Returns	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795487617776_az6i	2026-11-24 01:34:20.677822	/tax/individual	Individual Tax Returns	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795487672013_x3xf	2026-11-24 01:35:14.840546	/contact	Contact	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795484633444_3w26	2026-11-24 01:43:53.759302	/contact	Contact	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795484869595_5ea1	2026-11-24 01:47:49.819005	/tax/individual	Individual Tax Returns	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795484872353_qtxk	2026-11-24 01:47:52.867344	/tax/sole-proprietor	Sole Proprietor Tax Returns	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795484874609_f6o7	2026-11-24 01:47:54.859061	/tax/corporation	Corporation Tax Returns	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795485002783_nc79	2026-11-24 01:50:03.20996	/tax/individual	Individual Tax Returns	localhost	Chrome	Unknown	\N
ck_1795485161617_w0t1	2026-11-24 01:52:43.28241	/tax/individual	Individual Tax Returns	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795488799878_ffn1	2026-11-24 01:54:03.157869	/tax/individual	Individual Tax Returns	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795488830086_vj7g	2026-11-24 01:54:33.088804	/about	About	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795488845757_ork2	2026-11-24 01:54:48.657965	/tax/individual	Individual Tax Returns	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795488850233_a31p	2026-11-24 01:54:53.11489	/tax/sole-proprietor	Sole Proprietor Tax Returns	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795488856029_ncch	2026-11-24 01:54:58.913216	/tax/corporation	Corporation Tax Returns	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795488866540_3akf	2026-11-24 01:55:09.449971	/tax/filing-request	Tax Filing Request	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1795489007798_tr6u	2026-11-24 01:57:30.810845	/tax/filing-request	Hero · Filing request	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795489112375_mygh	2026-11-24 01:59:15.332135	/payroll	Payroll	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795489124365_a9vd	2026-11-24 01:59:27.258211	/contact	Contact	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795489132830_ljoa	2026-11-24 01:59:35.714895	/about	About	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795490557123_zacz	2026-11-24 02:23:19.989947	/about	About	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795490576277_uy0t	2026-11-24 02:23:39.276327	/	Logo	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795490578749_5531	2026-11-24 02:23:41.596385	/about	About	adept-ochre.vercel.app	Edge	Calgary	\N
ck_1795487610630_b7kz	2026-11-24 02:33:33.977724	/book	Header · Book a free consultation	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795487631065_jtct	2026-11-24 02:33:53.504839	/book	Header · Book a free consultation	localhost	Chrome	Unknown	\N
ck_1795487722390_ibld	2026-11-24 02:35:24.80742	/about	About	localhost	Chrome	Unknown	\N
ck_1795487725706_zkds	2026-11-24 02:35:27.902673	/	Logo	localhost	Chrome	Unknown	\N
ck_1795487733141_dc67	2026-11-24 02:35:35.418109	/	Logo	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795487744681_fu15	2026-11-24 02:35:46.978445	/about	About	www.adeptbookkeepingservices.com	Chrome	Regina	\N
ck_1795487779981_dy6s	2026-11-24 02:36:22.249092	/bookkeeping	Bookkeeping	localhost	Chrome	Unknown	\N
ck_1795487781258_4sxs	2026-11-24 02:36:23.460907	/about	About	localhost	Chrome	Unknown	\N
ck_1795487783988_4bwv	2026-11-24 02:36:26.159593	/book	Header · Book a free consultation	localhost	Chrome	Unknown	\N
ck_1795526513677_yuhp	2026-11-24 13:21:54.231827	/contact	Contact	www.adeptbookkeepingservices.com	Chrome	Kolkata	\N
ck_1795658431978_udrm	2026-11-26 02:00:32.056105	/contact	Send message	www.adeptbookkeepingservices.com	Firefox	Singapore	\N
ck_1796316182830_g4xl	2026-12-03 16:43:04.016568	/contact	Send message	www.adeptbookkeepingservices.com	Android	Frankfurt am Main	\N
ck_1796324638474_fhk9	2026-12-03 19:03:58.869527	/about	About	www.adeptbookkeepingservices.com	Chrome	Grande Prairie	\N
ck_1796423854306_3il6	2026-12-04 22:37:34.709564	/book	Header · Book a free consultation	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1796719118297_ed2x	2026-12-08 08:38:39.431842	/book	Hero · Book a consultation	www.adeptbookkeepingservices.com	Edge	Calgary	\N
ck_1796825134519_j9xo	2026-12-09 14:05:36.148853	/contact	Contact	www.adeptbookkeepingservices.com	Chrome	Antananarivo	\N
ck_1796941950499_8gvj	2026-12-10 22:32:32.447275	/tax/filing-request	Hero · Filing request	www.adeptbookkeepingservices.com	Edge	Calgary	\N
\.


--
-- Data for Name: clients; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.clients (id, name, company, email, phone, type, since, portal_user_id) FROM stdin;
cli_05dfbf6dae3543c584336506	Yem		yemrising@gmail.com		Individual	2026-11-22	05dfbf6d-ae35-43c5-8433-6506a1e608ad
cli_7356eaf66da44e40adf119a5	Eniola marv		yunqmarv@gmail.com		Individual	2026-11-21	7356eaf6-6da4-4e40-adf1-19a5c871b01f
cli_1796333082667	Gbenga Kosemani	First Call Construction Inc.	benjamin@fccregina.ca	3062162104	Corporation	2026-12-03	\N
cli_1796334599162	SAMUEL SOLOMON ABASI-OBOT	Multi-Phase Industrial & Infrastructure Projects Inc.	samuel.solomon@multiphaseprojects.ca	3068079797	Corporation	2026-12-03	\N
cli_1796335694485	Adeyinka Adetunji	SAMGID Technical Services and General Contractor Ltd	admin@samgidtechnicalservices.ca	3068075420	Corporation	2026-12-03	\N
cli_1796336033265	Fabian Boersch	Rosemary and Rye	fabian@rosemaryrye.ca	3063512067	Corporation	2026-12-03	\N
cli_1796336470447	Jesse Daviduk	D&D Electric Limited	jessedaviduk@outlook.com	3065190102	Corporation	2026-12-03	\N
cli_1796337234974	Gbenga Kosemani	First Call Construction Inc. Calgary	accounting@fccregina.ca	3062162104	Corporation	2026-12-03	\N
cli_1796337450590	Gbenga Kosemani	FIRST CALL HOMES INC.	ops@firstcallhomes.ca	3062162104	Corporation	2026-12-03	\N
cli_1796338360645	Adedamola Adu	SONA Safety Consulting Inc.	aduadedamola@yahoo.com	3069995622	Corporation	2026-12-03	\N
cli_1796936729002	Oyin Sasha	Regal Maple Inc.	oyinfadesola@gmail.com		Corporation	2026-12-10	\N
\.


--
-- Data for Name: documents; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.documents (id, client_id, name, kind, category, size, uploaded_at, storage_key) FROM stdin;
doc_1795385830025_0	cli_05dfbf6dae3543c584336506	Personal Income Tax Return .pdf	upload	2025 tax return	330 KB	2026-11-22	clients/cli_05dfbf6dae3543c584336506/2025 tax return/1795382271965_Personal_Income_Tax_Return_.pdf
doc_1795387546432_0	cli_05dfbf6dae3543c584336506	Personal Income Tax Return .pdf	upload	2025 tax return	330 KB	2026-11-22	clients/cli_05dfbf6dae3543c584336506/2025 tax return/1795383988433_Personal_Income_Tax_Return_.pdf
doc-edad6e3c-6320-4b01-acf1-2da49af165b5	cli_05dfbf6dae3543c584336506	Personal Income Tax Return .pdf	tax	2025 tax return	330 KB	2026-11-22	clients/cli_05dfbf6dae3543c584336506/2025 tax return/1795384571666_Personal_Income_Tax_Return_.pdf
\.


--
-- Data for Name: email_log; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.email_log (id, kind, to_email, subject, status, error, created_at) FROM stdin;
1	welcome	yunqmarv@gmail.com	Welcome to your Adept client portal	sent	\N	2026-11-21 16:12:10.135693+00
2	admin-alert	exclusivemarv@gmail.com	[Adept] New client account	sent	\N	2026-11-21 16:12:10.54491+00
3	welcome	hello@adeptbookkeepingservices.com	Welcome to your Adept client portal	sent	\N	2026-11-21 17:52:37.333174+00
4	admin-alert	exclusivemarv@gmail.com	[Adept] New client account	sent	\N	2026-11-21 17:52:37.720827+00
5	staff-email	yunqmarv@gmail.com	This is a test email	sent	\N	2026-11-22 10:23:08.939281+00
6	verify-account	yemrising@gmail.com	3QPDMD is your Adept verification code	sent	\N	2026-11-22 21:10:32.536244+00
7	welcome	yemrising@gmail.com	Welcome to your Adept client portal	sent	\N	2026-11-22 21:11:28.584039+00
8	admin-alert	exclusivemarv@gmail.com	[Adept] New client account	sent	\N	2026-11-22 21:11:28.887435+00
9	tax-return	yemrising@gmail.com	We’ve received your 2025 tax return information	sent	\N	2026-11-22 21:23:02.349215+00
10	admin-alert	exclusivemarv@gmail.com	[Adept] New 2025 tax return submitted	sent	\N	2026-11-22 21:23:02.731524+00
11	tax-return	yemrising@gmail.com	We’ve received your 2025 tax return information	sent	\N	2026-11-22 21:46:41.984998+00
12	admin-alert	exclusivemarv@gmail.com	[Adept] New 2025 tax return submitted	sent	\N	2026-11-22 21:46:42.296239+00
13	tax-return-done	yemrising@gmail.com	Your 2025 tax return is complete	sent	\N	2026-11-22 21:47:46.61701+00
14	tax-return-done	yemrising@gmail.com	Your 2025 tax return is complete	sent	\N	2026-11-22 21:56:15.155392+00
15	staff-email	yunqmarv@gmail.com	test	sent	\N	2026-11-23 13:31:27.471329+00
16	proposal	yunqmarv@gmail.com	Your bookkeeping proposal from Adept	sent	\N	2026-11-23 13:45:46.421624+00
17	proposal-signed	yunqmarv@gmail.com	Welcome to Adept: your signed engagement letter	sent	\N	2026-11-23 14:03:24.785282+00
18	admin-alert	hello@adeptbookkeepingservices.com	[Adept] Engagement letter signed	sent	\N	2026-11-23 14:03:33.228552+00
19	contact	exclusivemarv@gmail.com	Thanks for contacting Adept	sent	\N	2026-11-24 01:51:56.090448+00
20	admin-alert	tax@adeptbookkeepingservices.com	[Adept] New question: Personal tax returns	sent	\N	2026-11-24 01:51:57.027811+00
21	contact	sherryzsdlt@gmail.com	Thanks for contacting Adept	sent	\N	2026-11-26 02:00:30.94567+00
22	admin-alert	hello@adeptbookkeepingservices.com	[Adept] New website enquiry	sent	\N	2026-11-26 02:00:31.34105+00
23	contact	brooksvictoria357@gmail.com	Thanks for contacting Adept	sent	\N	2026-12-03 16:43:04.664352+00
24	admin-alert	hello@adeptbookkeepingservices.com	[Adept] New website enquiry	sent	\N	2026-12-03 16:43:05.013157+00
25	staff-email	brooksvictoria357@gmail.com	Re: Thank you for Contacting Adept Bookkeeping Tax and Services	sent	\N	2026-12-03 19:33:49.458356+00
26	staff-email	yemrising@gmail.com	Testing	sent	\N	2026-12-10 21:07:17.730087+00
\.


--
-- Data for Name: follow_ups; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.follow_ups (id, lead_id, channel, subject, scheduled_for, status, body, sent_at, error) FROM stdin;
\.


--
-- Data for Name: forms; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.forms (id, client_id, title, due, status) FROM stdin;
frm_69ce0d7fa0e0103fe9	cli_7356eaf66da44e40adf119a5	Connect QuickBooks Online and grant Adept accountant access	2026-11-30	completed
frm_d44fe9535c44c19fe8	cli_7356eaf66da44e40adf119a5	Upload opening documents (recent bank and credit card statements, last year’s financials)	2026-11-30	completed
frm_f91582e90e0d23c95d	cli_7356eaf66da44e40adf119a5	Complete the agreed initial payment/retainer	2026-11-30	completed
\.


--
-- Data for Name: jobs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.jobs (id, client_id, title, status, completed_at, review_status, reminders, created_at) FROM stdin;
\.


--
-- Data for Name: leads; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.leads (id, name, email, phone, company, source, interest, status, last_click, page, utm, notes, created_at) FROM stdin;
lead_1795658429247	Sherry Zhang	sherryzsdlt@gmail.com	5366228255	Shanghai Dragonlink Trading Investment Co., Ltd.	Contact form	We want to outsource finance entirely	lost	2026-11-26 02:00	/contact	form	Annual revenue: $5M–$20M\nBiggest financial challenge: Please let us know if your firm is currently accepting new clients and whether these services can be provided remotely. An acknowledgement of receipt of this message would be appreciated.	2026-11-26 02:00:29.740127+00
lead_1796316181946	Victoria brooks	brooksvictoria357@gmail.com	(306) 942-7803	Oil limited	Contact form	My books are behind	new	2026-12-03 16:43	/contact	form	Annual revenue: Over $50M\nBiggest financial challenge: ‎Hello,\n‎ \n‎I’d like to learn more about your services and how you could assist me with my project.\n‎\n‎Could someone from your team please reach out to me by email so we can discuss my needs and arrange a short video call if possible?\n‎\n‎You can reach me via email at brooksvictoria357@gmail.com	2026-12-03 16:43:03.635254+00
\.


--
-- Data for Name: messages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.messages (id, client_id, author, body, at) FROM stdin;
m_em_em_1795342988768_0	cli_7356eaf66da44e40adf119a5	adept	This is a test email\n\nHello Eniola, please let me know what you think about this website	2026-11-22 04:23:09.040937
m_em_em_1795440687444_0	cli_7356eaf66da44e40adf119a5	adept	test\n\nthis is a test for eniola	2026-11-23 07:31:27.649187
\.


--
-- Data for Name: portal_invites; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.portal_invites (id, client_id, email, token_hash, expires_at, used_at, revoked_at, created_at) FROM stdin;
\.


--
-- Data for Name: proposals; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.proposals (id, client_id, lead_id, title, amount, status, sent_at, accepted_at, created_at, details, token_hash, viewed_at, decision_note, decided_at, signed_name, signed_at, signed_ip, signed_agent, document_key) FROM stdin;
\.


--
-- Data for Name: site_settings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.site_settings (key, value, updated_at) FROM stdin;
firm	{"city": "Calgary, Alberta", "name": "Adept Bookkeeping Services", "email": "Hello@adeptbookkeepingservices.com", "hours": "M-F: 9am-6pm, Sat: 10am-4pm, Sun: Closed", "phone": "+1 (587) 216-1942", "short": "Adept", "country": "Canada"}	2026-11-22 09:56:01.678408+00
tax_season	{"openFrom": "02-20", "pastYears": 4, "submitFrom": ""}	2026-11-24 02:26:35.832573+00
\.


--
-- Data for Name: staff_emails; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.staff_emails (id, batch_id, client_id, lead_id, to_name, to_email, subject, html, status, error, sent_by, created_at) FROM stdin;
em_1796326429476_0	batch_1796326428465	\N	lead_1796316181946	Victoria brooks	brooksvictoria357@gmail.com	Re: Thank you for Contacting Adept Bookkeeping Tax and Services	<p style="margin:0 0 16px">Hello,</p><p style="margin:0 0 16px">Kindly schedule a time with us using the link below</p><p style="margin:0 0 16px"><a target="_blank" rel="noopener noreferrer" href="https://cal.com/adept-bookkeeping-tax-and-services" style="color:#0b1a2e;text-decoration:underline"><u>https://cal.com/adept-bookkeeping-tax-and-services</u></a></p>	sent	\N	Yemisi Ehineni	2026-12-03 19:33:49.484681+00
em_1796936837748_0	batch_1796936836719	cli_05dfbf6dae3543c584336506	\N	Yem	yemrising@gmail.com	Testing	<p style="margin:0 0 16px">testing</p>	sent	\N	Yemisi Ehineni	2026-12-10 21:07:17.756816+00
\.


--
-- Data for Name: tax_deadlines; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tax_deadlines (id, "position", title, lines) FROM stdin;
1	0	Individuals	{"Tax returns due April 30","Payment due April 30"}
2	1	Self-employed	{"Tax returns due June 15","Spouses due June 15","Payments due April 30"}
3	2	Deceased taxpayers	{"Later of April 30 of the year after death, or 6 months after the date of death"}
4	3	Trust	{"Estates trust return","90 days after the year end of the trust"}
5	4	RRSP	{"Contribution deadline is the last working day of February each year"}
\.


--
-- Data for Name: tax_returns; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tax_returns (id, client_id, tax_year, status, current_step, data, submitted_at, created_at, updated_at, completed_emailed_at) FROM stdin;
tr_cli_7356eaf66da44e40adf119a5_2025	cli_7356eaf66da44e40adf119a5	2025	draft	0	v1.9tBeRrDEiPmq14S9.f9ll-RvgNeU6LCMhHIswjA.PY_GLRBZvXzCkZMlXJABeK9s0sUenaCOeofgw3u5R6yJezAVlYnDHpGKEQDnBDHocRkwmss3IelkfMdU8qIA4gjB0-GHAWcXF-1I0wpV0XTCQ2yCIhZbPj6N5WIisuxOYCIAYA8wMAjKV2b4qsA6rDYD8rpAdpqzyl7ktxivQpv9dwrPJtn94faF7kIKxTcUNapoaSgHLdCAgm_BTXTpb999YpjtDI8P1hq_fDxSgFNv77TeffniVdzycpEmFsh7K5-1KtLY-ynRII-PCCEyx3FKO9zQFH9ov3Zr0jrIbkMNIOizKivTNeCghuZPnvoLG68s3dP2fWyVyHDbTgpeL-HCEq4c5HXSYGarUsc9HOpyAQCKcIltT4pAr-s7yEiwmMzpw0eXtohWnu-_6inlxf-BviUzNkH8GwbDdfhsGot3sXsuUAtwDgFmRbpxG-R98vaJgGdgZV5bjyOwM7LGUGLSH8dBazDyzOGotX9rFkx1e2-bAKPDQYplg3mfUMlAKJDZuwzaBYw0zRfK-xi2o24_Ge16KpTu0XdOE3ufoZrPPB6UNQSx2bah-vaUNOqTqsEeruPF3kL4LwuwDJTdpMSmiBNjYVsx6j2xGKs9ayh3QKrjfvYvUBeagQJ9fgK_8XW7Qu2ezoNxcvOTafgNJO1IBYHWCWkE57qUrUbEGcstq5q2OAS06y3xT84etKbtkiAwdw1FCmuvjr9IGi_lRT6Ih47Jadoe4IOKQ9WMGX5Nlx_UlW4y1UsMgXEAqXk38M7kzQCqD-lNjoEh_z5QUeYbw-zveCkTr9J25-S_I08aGWgP5U5U3aKympurRB3dRv_wDpjaySC4TRHIdoKI848aDoj6WH6UEmoWMmqYhbeFuHgIWursafSQsqfmkzIvrS3SZTQKGRYwXSXHohG88NhSSqpFDFdTA3R_bDvlLjxyO4-dPme_Dlj64iPjdsDE_Exz487RudwEZH2DoeXqpWNJR_ev5tIJOjIhBDy92-yRjDEbbmIHv5929tXDMFSvlR6gE9DmbpUGuWiIzTMx5PANXJDyd7d9wH6boJez6ppxWLpmgvXwPJ7BUE1mi-LBe85AOVurP3VF_4WcqDabbsSIpAjflozka3nC_t4nMPrDq3mJWzPht2oLqa0eCc51P0mmAs40qOIrY0CGfGOaBEMmYSXRw-TMnKp9Kn9xgO6VKb-4n6lDpSBZin026byXE2NMGM_2X_MQmYZQVY_Q-FWNkB8SHSmYQDZgmDt0aGb28zBAJzp1aPz1lWmN_pD1XkbZFUBie442z_wYXOH7ZvJ1LjrjIiwFcz4viNUGPzjeBYN0LRb-EagxGzCXGKsSdfyiBSj--6_UH68YAIEeyusg1ZHQl1aRPAt59d4vS76ggcyy-xtqLWV78_Y2jK3YXnAfJkYeNiI6qElCNFit69W2uOo9GG-ahypanRN2G4sZIMyBJr92x4xD7YGgpRy6nduwE0JwmEoR2HmGycy2r97LVxKApMYE3_iVVtOyq_EGuR3Ul5LpBOsKd_f5dDP4yfRMyxVsOwod8tQk6hS2c6ZdcV3KiRRDNBaKMr1wuKEZ631DHoKac0pIsD5QWuRkXZ2B5GdBC9GQzqMaXdX_v_ECkOLlcTnxLzoXLCbcC78hTXqdSUGr1F2HdBbmInqapDyCVS0guDlPVvuz7_BAM1gPV_Nrhis9hbe1P3ToE70dPkiRW5sZmUN0lSD6fDKiJM5UYbYhAQuZ0PMY-0n1PyDygsgIzb-_tbLj7YxmuUOO9y09PMuvSEn4MXXZlh4a39K_vb1K8APukIkOnvcEYH7E9tVnazIOMKpmiLQSFWZPbtbmrMEGKapYc2B6HAOZVqjqpN1dawlTKmq0vKLKEfj4d9-mtFysPEgzYXweTL7M1-Yi3w8URbdvLOTEZ1YdTSSpAqQcel0IDnW7taVZ7iFcR88G5_SkLvnYw5-cuXl8NXma8hY8GyEgySuLyGAGtHO_Ph_odizF1U5uo_IXZ6RNpsV_H5hy0zEa7QINP4mvbcJi_fIW42BUNDTt44kGt0PN2YrNgQ8amwRmInKOelyQPSG76mCdLWrCjC46IDXw86supoou4qtgnsZ8MTyIkV4arkOk-q1olejue7ZtPamUh4QhfPVl8zl3A_k2E-4-BLIrDoasHkgFwBqvoEsi60QFLf-Dces5nGPHWfFEgMNkeSmiyicZ6S4r6CMDLKhBVyBHhOpEIATsGFkhZJB56YETpbrg1EGWl_Ex755jOOj8PH7XsbPzHJIcIzpwQHgFjkDNP2gsyVbKjxvFHbc0-sGx9FipqZpjNTRBY5SOXTQ2NDQAizWLghBkff2_ScUltB3_j4QHqD-G8TYzWqeGJZ_X4q9TqR-sRha8YOQ51pT1TYadGTJ5VMC-MO6u8CT7X7dlFScecQJ9qQb93ms2aA48LohhCRnMKFHwPZNYiPVZBElncuOcgljpFU9PcHuo_Cmjv5Aq0pJHxc-fsFTbEHEUwlCtzdL3FdsL312qxZuhww-uwI9KPxXez45QEmm_5_XFA1v7WWcC1sG8XzWGHxpufa28EOWGnogcLXa_v0GyGWL0D76sPllmhbSu7Xunbez2TTRjA_tL-oVkRAUbXU-Nk1ZBqm_SeURF1hEv28y79N50sC61O_IR_MJ9MLC7IFYpHCL_MM7tIQHuyw_yUNThg0o5916EXHLuOkP1eOK0rK0HaH7Iz-tX5pgTEQWdm2ADSdAf1AEDx_CA34LJPO8nI_ISOWYArKA4W04tky6xWYDzCS9dIgDM3JRpG3UmBFFkz_RKAD1_ngHpd_ytccyYYkV_Sf3bw5kmhx8TQeOBL-VCgXlcQA3a7WloE6vle8phFFTxei1Z5_tIpXM4cWlfKiz4lDJ9HyOD1R5Vp3EfRq_xD9vSXwQjU14N3GzSJUYFCQV-BbW4BnfI2FYm9AdnMzw4Dgji4pg9gNNJhtdi2Y3sFb8U3BQjOk24mkFQYm_38fSzfrsuh68VozI3lW7jxCy0tk7ybTAQyroTX_-7JoTwWj7pbJbjxn_cH3Vm_DYnxPKIx5PCHRFXItUy5VTRYm2qC0VaBE3LLpP8ZxXn_g2fNYyhpbLbUPF7aiTkYeHdON1fen1rkQDnFHxs-wuSTyiL-qAqK9mDMnw6vCN4uZ4FgJ-lUoUYjbSGUgq7IxUG0d3aHAxSGEVaW4SnM3kdosHesiC91yWDpKsgyRNby23ixn9KLdzUe9X-Mg-2SjjenHDU3dG3iRAveK295YSm-ZkbMVlA589is05ZiRne2rVX0PMeZT_3H8jYz66b9qEnOuXfk19BU6dl-pTTszqOBng-qjdqhFt7li-Q2tD-77HYscrU5lCEHqj0WWttRVasGV1KVfOZoW6UQUm7kwiVhyH8Ar6pWd9LNxN5DeC_PGGsWopmgAjLozbtqC8jR2nHBTd7t2iHAbPfVJoRvlLSHngWhAjpeS_w03b6ecJEYPZPlweMNb2rkfvR2lp60l5JcaTgV4OoTrzxAtO7MaiE5hxXvukL1nVX6d3qbe-xahfEPTc108I1Vc5gxhXSBCmVXwYXCOg40LTy5MFu0Zg0AP_-qAaGKV4kUk-2GLzurJO1oExQg7xi6zzuqTOinsR4nqXuJ9Z_6xGbbNFVANnwQP599MX3EHf_DDndlvg5H_Q_SsV3vuwUdZTP_iIKAlzzVoUzVmMYHntApwcbDwDAPJw	\N	2026-11-22 10:43:58.532396+00	2026-11-22 10:51:24.185774+00	\N
tr_cli_05dfbf6dae3543c584336506_2025	cli_05dfbf6dae3543c584336506	2025	done	99	v1.G-aDt8kGIvqhG28i.Oi_hkyLiYYmuNTSiEPHVSQ.X8LwG1vFckX9cnGvDH5z2o6m_9rl4KtOurTus2PVYcw10QsVF7DKkA20gD_8QpJ5ouU3mbROa7ymNvEVD92LTJmcb4X8aXeA5cY2Kmi7mmozv2SQvj7GbYMAHBhJvhumxh3_latgqqKPoa-7zmVZyEu-MO8YNbdJ6LUu0SoqoG-7Lh43bWkNgMvqnvlI306epHHNfjhq5XQXgk_-4h_5cV6NzkvhtEkha4HnmSC39va52XUpchQqeJNqC4FL7ESCXPu_imLJkyiiU6AFQEQrZmqE04CY8A9FRxARgiIalCqeME1PbwFXSthePS4fJqgOt7IRX6v6hekNhWmeG9_HtR8Q5wlssGaehKYzovmdFZGcPjaVFMZtH6TOAvL1XCo8t-DtV-GOERjBbplBsLcq6Vxz3ppPui5va4TlzjZowIWGpG6uQ6TR7wnK6t0KbKYkeUKKMeJtbh1E8Q1AkTKRi5dS9lSZpFuQy0cuqkfdKkdPm10D9t98N4rqwOw6I_hQLMgvNJlYsWwtxiYSPmmzRR8KtCKTp2sESAPK4abldcUrdK2HxNO3hiprZoaSEhYzb6Z7jpZlKezSyGvv2-zK80kwtLi_aoU0bDu7sPoeMEgbDfSbbmtrBLOzkxKglV_jqKtgqxVv0--lF37a93teJsj-d81KkY_vCbTg9Ey-rPCLGjoB4FV4Evg5k08bLNrAoh3QJ0pfAXHhrq-jIA8r0B5fOOByb8pP4eWGaDeaQ_DOwkFebS3ffgW7gpCMGQ6okkGucaVdy-WJme-LXMYukzASby14IvYeL8yVgOTuZ4uUTDE329rrdNqLfHaERjrrzZ5I-54qGClXY3Crcftuac2hch5sfe2RE-0MCRCESTzriu_Hsu000dNa7sFY7tzpQshfhEprkl6LQibqLEN0DtBrvZxoiEIUwiUz5tMwHh2ALEVUAnElpo1R793i_WHqPjrC9aqoPNo3sH635LMLKQ_x2_hzpy9QUvluU2HikpJtw2JF1lOw1xKodMMtIlhxCCTmVXYJB1CMdgwsjZX5L3ZF2-wGWfLzba86FELIhWoXiPoEg8K7qS3I9lvEA9KwdDvoGq-8Wva9CJ2pBNQAf3q1mor9EsQZImH8e_ipkfpaLCQqq-j0L9sPjl2uXnaPvktjDiZr_hTYg0_itwlepYQD7-JRrZr8_FtqWKm3z8s4v6pxhAdbPmRC5C_sGuMfAqhPMTISe0HVHZKyyxCRGkeCnsbxzUuu_ZiMfq71KqaV1cWi2aR-PhD4VmTjCIPZWroPSDZLRqpIFGaBlSnoPOr-yYaXTyqrTsFEvIb23adRaH2bt6xKkb92Y_LNsiDbEKzHLsx4HlGZ7RCZPqvg9LZtzhCQsjvQ6J4FajZ2GDNi9VdZUcKPEsxAxgk3MO6uHkShCpXKhz6j4tBq_Yra7jIHcRxuaPF8YMYngLCGCInrI06uIhwrLQSON6BVHz0dA60c9Qi4eeEmg4AHbtrWY7FpjzdHGRht932e6hSQSBM58XvnqVnHJ_eTXdUtYodVaytUG19Y7aAQVpPdji-waM6OevIGkXDdnh8DxK2LqN0z3nQtMjS2qKomHbxah8VQnpSDu-arv2qIk8xK3rz9lKAdKhjIX3ILxbeOyEacJJTwYrOZCNT2PZyT0-6-Vm1YYJYAMT-UvvjhFq0AoSBhF58DflI1oiQQBsy529vcfrF34TEMy1t-y-rW8dX4kYiLnz4imstmAwflK4x02XZegXRLTAhumLQou2SzcFd0UXCM0PkJWej9fLrKiWD3MfkDbBtcTosPzxNXgg-6b5FtENoCIXzHeWUdARxNtAL-OQaD9QAo2VPoUl5FRrVK0utDHkorUDcrl3ejJDtKxChkiuYmJsFJzsdanGx3E9uJ4dd1BRdeLSjxBTuoSq-20FOpxLnGjXUOW_QZzbyMnoTm0T4THyj0WNLWEGQtsWloGL6OsC_xmS-DmbobBHl8tAbFWfwwH7sreMsERVkav8CGJ6VYW1vh4R439QVYGxYGvdJMw5PZEt3PS5T5ks7YE0rTsEoFZ6BuvBkqeX8XasCFh_8PA5HP-kiOKZB6XGuamqGFBs_Or9AbenN90q-VEXcinuQTGhaK00ZeF0wPwEryK_Wq61y91QZN9B_DYovUGsGEn1lvfADJ10JVRL7EpiPZ4mX8OJCGUJNoF6CVoearA0WkIuXRF03hrgcnGcC4yr4YP1ByNCNcH4N_Z4zMzmj3yRIDcnd1prwpmC17g3CB1_Dx_0C_VyK6g2TcDcslkO8ig6KV5-wCCrfrwNOWQAHY7LCc8sWcNntCVE12u3Xf2kGStbURMZ9zAuFUj-anEhcDDnVc4-V9vHN0ndRXsBYDqEiOt7cyo8ejJ0QqjqYRimGSDiSD1wdd61Jpm3WDA4K-I24MllsXdbKyfmMchDgC3Za85AJy7YOiV57FjnT-H-TfwPnWlyDLHKz21luJENW6DqdFnZvBzoK-1oE3zd-BBa7RGa9Q6YuZXLbCekEz-0_xDHBq9ulEImN8UaS1N9XtSBWBEXagvwR6CWpkz2sKyTX9whpn4kMca8XLmpukAONI9IEr1_wSWtNla-dUcmMtkCmlELx6oUHOYCQ4FKViO07SQarEW8_bMtuC6wfvhErNRyz4iZQVP24dKGUkpm9BO6PNGcZ7iF07bVXUVAatcXNUbx3BAOG2R1rZ_9b7ReVASu-cC5iY8kHpdBUFyPFyXBPH_eoB3K4eI5ak0u_qmvMNgiDO7KexpBeRd2wOZeYE-ZbRk7SFb1-nMfKtcLP8MBrGJSJKfQrg4Z5CZV3BLwXlZcb7Cw_BAnIaMwUC0pdOvVJm8yCvINoJ4nL6uT0EEYUmGibmoOiezQ832wBauadNb65aecBP2tGIt4eHYYvN707FcvFzkJaDcU44G1aQU8Q1FJaSjXcP4N-MM1xMPQiVUjqiBkxn4aKChAPjj9YOlCYEBNevRIYQFRfT8I4zOQ-o_2HSfq4oBPco3hDYHwKrH6NYKQ10Y012FNl8rxB19_JzB0Ui4SHdCBQRl3NaJ7GSIqdubMjw15ojKS5_6sXUc8bkdRMWNI3C3NDKcjYbU5CL1WWI9Fv8REnh6OUOytnVlaJrLBwa8GTauibDbk2GZEsXQFpE17MvKi3x9pfna-a54U17TKN8uw3IGGEVIXLCHjUTgBbZbuGZWrQ20IngYloj4ctA8wbXUu43wAKuiHVun9VupTjRT_mR9V_zZs4qmATV4cbRS6L34pr-3LTNwYtZA_3hB0C5AHt8UDqYqqOR2gi89j8cWzZSOleKQI-20QEE4Hqr8QJbfovF6s8CH_CFBD02f5j2b-E4TYKPOyt_UoH7CarcCG8DfA48dmNqsDS2SV6wRxAHJNMSRl3YJYyccxDyZVum6K2tbiB845nTuPkSuZ_VjqX1e5moC6mBw5XBjR3awEb725mmVf9-sCOfaqgNdeCr9AufZurkDbp3aY-o_JusaPImrFH-wjiGw8myS4Bxztw09AUpn-0SiEHw6J3fil5ofPgVnD-KZ0dO3yTy8HZNBZfHRiDRU0sYu3lv0yg_qV-xjGxgXT6NQBbXX7p7TLETLJUGkmuSu39Qx7jqZ3mjoyRl83wrFNWvw16gjIaN0fG-U5kTd9Q8r9b96gzpdOV5xMTZqcaT8gz9VMV1ygnJe_9MTeX9zStu0_z-yhl4jnGMq8Mcd5-9ldATMDTQRalrXNDnMqefeeZWMMXoc0_-mMMTvm5E80cWzSEYq3Bz5g9XcoaZey8qr5jmwflreQt_MjcTNk8B8yGNrHJhCtiXq5AZ2YNX-fecxrZFeYILPbQv1OxibU9LwoU6ByHSFFG67HZ0wxgQdELt2aVL6cCHZxgDDWgSmLFTtpkHVLeK_Ugf12_oUHR5DKOecnt1lXDQ2iLEuZXeBN1_N-I7a_rQN9P1Cvbl9gD5Hz4tH39B6OJFU_fCwclJic2QGEvM1ZvT7D066j6P3eqdkpBCIB1qajt-flGUB5N31bXO0RB2HVBSOqy202Y1GIlokX6kgUiQnXTGkgJN5-tRBImHs9tco9Zbc30rbhTL-shi302IIKKpsCqUjeds4OGJuVQ0O1Ju0fhNcKITnWuUB_ossN0zX6vGh_ThK-Pzt1ARYJnoMSl3IDZVm38rttzJua-o8rQuWpWOqrGqj3GGr0knXPgZNE3GME2n4qRB6gx1pZzofjKKj77HjTF6CWtbZBWyhoipPlX-QK7vJUbDq03ymV7xWTHu7ZGc5aXWds81vVyBANOo3cimORxtQ8wDMiVFc_f2xHYS5HgEa_5OtsQtfDJD9Gs2HvKZ-alee_9QKp1fx2Zhq9kLhLWl7ddKIa7tFoh4MfWZXeXFzXUTLzAEV_ZsulTKYNRttrabHmDj0LNqmEfetxqxn4ItJ6Kn5g3WXcsNcuCPt0M4zzQKi47EYmIEzA90dKOmciNe9nBVOUcfInHYvhOX32UgNZSr1hO7vuKJnU4ghiBERcan93Hu1TtEQKqL2UIVXPyaVRg3r9xEbZL3q1taYgnPJcd8aT23Oe35lHedr2cTv61GEQGEvWtEEI3shwjTkVDQsd-ffwVI5mQOjAccu7O1A0_DztoKTPTR_roUGvNnsl_lmYevuNsu8LRC5MrQ6ghGY8ac71FEkhXl0cwBQ6c91SE5iplVxtSDpolffWEIZ5hZaxyyleV6JOI	2026-11-22 21:46:40.594+00	2026-11-22 21:12:58.22411+00	2026-11-22 21:56:12.806953+00	2026-11-22 21:56:15.174543+00
\.


--
-- Data for Name: testimonials; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.testimonials (id, name, role, quote, featured, created_at) FROM stdin;
t1	Jide Jokodola	Small business owner	Adept Bookkeeping Services is really experienced in the delivery of her services. I’ve been patronizing this amazing company since 2024 and I must say they are the best.	t	2026-01-01 00:00:09+00
t2	Bolaji Gift	Individual tax client	I have an excellent experience with my tax consultant. They are highly professional, always timely and incredibly welcoming. Their expertise made the entire process smooth and stress free. They provided clear guidance, answered all my questions with patience and ensured I got the best possible outcome.	t	2026-01-01 00:00:08+00
t3	Bunmi Obanawu	Personal tax filing	I used Adept Bookkeeping Services to file my taxes and the whole process was smooth and straightforward. Yemisi was highly responsive and always ready to answer all my questions. I highly recommend them.	t	2026-01-01 00:00:07+00
t4	Amara Cole	Corporation, Calgary	Monthly books, GST, and payroll land on time. The client portal means I stop chasing email attachments at year-end.	f	2026-01-01 00:00:06+00
\.


--
-- Name: email_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.email_log_id_seq', 26, true);


--
-- Name: tax_deadlines_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tax_deadlines_id_seq', 5, true);


--
-- Name: account account_pkey; Type: CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.account
    ADD CONSTRAINT account_pkey PRIMARY KEY (id);


--
-- Name: invitation invitation_pkey; Type: CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.invitation
    ADD CONSTRAINT invitation_pkey PRIMARY KEY (id);


--
-- Name: jwks jwks_pkey; Type: CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.jwks
    ADD CONSTRAINT jwks_pkey PRIMARY KEY (id);


--
-- Name: member member_pkey; Type: CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.member
    ADD CONSTRAINT member_pkey PRIMARY KEY (id);


--
-- Name: organization organization_pkey; Type: CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.organization
    ADD CONSTRAINT organization_pkey PRIMARY KEY (id);


--
-- Name: organization organization_slug_key; Type: CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.organization
    ADD CONSTRAINT organization_slug_key UNIQUE (slug);


--
-- Name: project_config project_config_endpoint_id_key; Type: CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.project_config
    ADD CONSTRAINT project_config_endpoint_id_key UNIQUE (endpoint_id);


--
-- Name: project_config project_config_pkey; Type: CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.project_config
    ADD CONSTRAINT project_config_pkey PRIMARY KEY (id);


--
-- Name: session session_pkey; Type: CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.session
    ADD CONSTRAINT session_pkey PRIMARY KEY (id);


--
-- Name: session session_token_key; Type: CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.session
    ADD CONSTRAINT session_token_key UNIQUE (token);


--
-- Name: user user_email_key; Type: CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth."user"
    ADD CONSTRAINT user_email_key UNIQUE (email);


--
-- Name: user user_pkey; Type: CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth."user"
    ADD CONSTRAINT user_pkey PRIMARY KEY (id);


--
-- Name: verification verification_pkey; Type: CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.verification
    ADD CONSTRAINT verification_pkey PRIMARY KEY (id);


--
-- Name: account_verifications account_verifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account_verifications
    ADD CONSTRAINT account_verifications_pkey PRIMARY KEY (user_id);


--
-- Name: appointments appointments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_pkey PRIMARY KEY (id);


--
-- Name: checklist_items checklist_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.checklist_items
    ADD CONSTRAINT checklist_items_pkey PRIMARY KEY (id);


--
-- Name: checklist_marks checklist_marks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.checklist_marks
    ADD CONSTRAINT checklist_marks_pkey PRIMARY KEY (item_id, month);


--
-- Name: click_events click_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.click_events
    ADD CONSTRAINT click_events_pkey PRIMARY KEY (id);


--
-- Name: clients clients_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_pkey PRIMARY KEY (id);


--
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);


--
-- Name: email_log email_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_log
    ADD CONSTRAINT email_log_pkey PRIMARY KEY (id);


--
-- Name: follow_ups follow_ups_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.follow_ups
    ADD CONSTRAINT follow_ups_pkey PRIMARY KEY (id);


--
-- Name: forms forms_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.forms
    ADD CONSTRAINT forms_pkey PRIMARY KEY (id);


--
-- Name: jobs jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (id);


--
-- Name: leads leads_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leads
    ADD CONSTRAINT leads_pkey PRIMARY KEY (id);


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id);


--
-- Name: portal_invites portal_invites_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.portal_invites
    ADD CONSTRAINT portal_invites_pkey PRIMARY KEY (id);


--
-- Name: portal_invites portal_invites_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.portal_invites
    ADD CONSTRAINT portal_invites_token_hash_key UNIQUE (token_hash);


--
-- Name: proposals proposals_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proposals
    ADD CONSTRAINT proposals_pkey PRIMARY KEY (id);


--
-- Name: site_settings site_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.site_settings
    ADD CONSTRAINT site_settings_pkey PRIMARY KEY (key);


--
-- Name: staff_emails staff_emails_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff_emails
    ADD CONSTRAINT staff_emails_pkey PRIMARY KEY (id);


--
-- Name: tax_deadlines tax_deadlines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tax_deadlines
    ADD CONSTRAINT tax_deadlines_pkey PRIMARY KEY (id);


--
-- Name: tax_returns tax_returns_client_id_tax_year_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tax_returns
    ADD CONSTRAINT tax_returns_client_id_tax_year_key UNIQUE (client_id, tax_year);


--
-- Name: tax_returns tax_returns_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tax_returns
    ADD CONSTRAINT tax_returns_pkey PRIMARY KEY (id);


--
-- Name: testimonials testimonials_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.testimonials
    ADD CONSTRAINT testimonials_pkey PRIMARY KEY (id);


--
-- Name: account_userId_idx; Type: INDEX; Schema: neon_auth; Owner: -
--

CREATE INDEX "account_userId_idx" ON neon_auth.account USING btree ("userId");


--
-- Name: invitation_email_idx; Type: INDEX; Schema: neon_auth; Owner: -
--

CREATE INDEX invitation_email_idx ON neon_auth.invitation USING btree (email);


--
-- Name: invitation_organizationId_idx; Type: INDEX; Schema: neon_auth; Owner: -
--

CREATE INDEX "invitation_organizationId_idx" ON neon_auth.invitation USING btree ("organizationId");


--
-- Name: member_organizationId_idx; Type: INDEX; Schema: neon_auth; Owner: -
--

CREATE INDEX "member_organizationId_idx" ON neon_auth.member USING btree ("organizationId");


--
-- Name: member_userId_idx; Type: INDEX; Schema: neon_auth; Owner: -
--

CREATE INDEX "member_userId_idx" ON neon_auth.member USING btree ("userId");


--
-- Name: session_userId_idx; Type: INDEX; Schema: neon_auth; Owner: -
--

CREATE INDEX "session_userId_idx" ON neon_auth.session USING btree ("userId");


--
-- Name: verification_identifier_idx; Type: INDEX; Schema: neon_auth; Owner: -
--

CREATE INDEX verification_identifier_idx ON neon_auth.verification USING btree (identifier);


--
-- Name: appointments_cal_uid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX appointments_cal_uid_idx ON public.appointments USING btree (cal_uid);


--
-- Name: checklist_items_client_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX checklist_items_client_idx ON public.checklist_items USING btree (client_id, "position");


--
-- Name: click_events_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX click_events_at_idx ON public.click_events USING btree (at DESC);


--
-- Name: clients_email_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX clients_email_idx ON public.clients USING btree (lower(email));


--
-- Name: documents_client_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX documents_client_idx ON public.documents USING btree (client_id);


--
-- Name: email_log_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX email_log_created_idx ON public.email_log USING btree (created_at DESC);


--
-- Name: follow_ups_due_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX follow_ups_due_idx ON public.follow_ups USING btree (status, scheduled_for);


--
-- Name: forms_client_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX forms_client_idx ON public.forms USING btree (client_id);


--
-- Name: messages_client_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX messages_client_idx ON public.messages USING btree (client_id, at);


--
-- Name: portal_invites_client_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX portal_invites_client_idx ON public.portal_invites USING btree (client_id, created_at DESC);


--
-- Name: proposals_token_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX proposals_token_idx ON public.proposals USING btree (token_hash) WHERE (token_hash IS NOT NULL);


--
-- Name: staff_emails_client_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX staff_emails_client_idx ON public.staff_emails USING btree (client_id);


--
-- Name: staff_emails_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX staff_emails_created_idx ON public.staff_emails USING btree (created_at DESC);


--
-- Name: tax_returns_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX tax_returns_status_idx ON public.tax_returns USING btree (status, submitted_at DESC);


--
-- Name: account account_userId_fkey; Type: FK CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.account
    ADD CONSTRAINT "account_userId_fkey" FOREIGN KEY ("userId") REFERENCES neon_auth."user"(id) ON DELETE CASCADE;


--
-- Name: invitation invitation_inviterId_fkey; Type: FK CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.invitation
    ADD CONSTRAINT "invitation_inviterId_fkey" FOREIGN KEY ("inviterId") REFERENCES neon_auth."user"(id) ON DELETE CASCADE;


--
-- Name: invitation invitation_organizationId_fkey; Type: FK CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.invitation
    ADD CONSTRAINT "invitation_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES neon_auth.organization(id) ON DELETE CASCADE;


--
-- Name: member member_organizationId_fkey; Type: FK CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.member
    ADD CONSTRAINT "member_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES neon_auth.organization(id) ON DELETE CASCADE;


--
-- Name: member member_userId_fkey; Type: FK CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.member
    ADD CONSTRAINT "member_userId_fkey" FOREIGN KEY ("userId") REFERENCES neon_auth."user"(id) ON DELETE CASCADE;


--
-- Name: session session_userId_fkey; Type: FK CONSTRAINT; Schema: neon_auth; Owner: -
--

ALTER TABLE ONLY neon_auth.session
    ADD CONSTRAINT "session_userId_fkey" FOREIGN KEY ("userId") REFERENCES neon_auth."user"(id) ON DELETE CASCADE;


--
-- Name: appointments appointments_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE SET NULL;


--
-- Name: checklist_items checklist_items_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.checklist_items
    ADD CONSTRAINT checklist_items_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: checklist_marks checklist_marks_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.checklist_marks
    ADD CONSTRAINT checklist_marks_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.checklist_items(id) ON DELETE CASCADE;


--
-- Name: documents documents_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: forms forms_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.forms
    ADD CONSTRAINT forms_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: jobs jobs_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobs
    ADD CONSTRAINT jobs_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: messages messages_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: portal_invites portal_invites_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.portal_invites
    ADD CONSTRAINT portal_invites_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: proposals proposals_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proposals
    ADD CONSTRAINT proposals_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE SET NULL;


--
-- Name: staff_emails staff_emails_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff_emails
    ADD CONSTRAINT staff_emails_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE SET NULL;


--
-- Name: tax_returns tax_returns_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tax_returns
    ADD CONSTRAINT tax_returns_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict Eis5ypEFZX9r22ZpbtTNtW8UhViFwAvPo4orZfebuPnCCPclXyZpbVMtWMkJiQL

