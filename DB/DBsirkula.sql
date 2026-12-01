--
-- PostgreSQL database dump
--

\restrict MXhCaWLVMGwIScWivTGJNRsuaf9HupATEMaskAAe4CmWpK5AdTsyBE9x4IUjUy3

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: Store; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Store" (
);


--
-- Name: menu; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.menu (
    id integer NOT NULL,
    toko_id integer NOT NULL,
    nama character varying(100) NOT NULL,
    harga integer NOT NULL,
    deskripsi text,
    harga_normal integer,
    jam_ambil_mulai time without time zone,
    jam_ambil_selesai time without time zone,
    gambar text,
    stok integer DEFAULT 0,
    batas_jual timestamp with time zone,
    aktif boolean DEFAULT true
);


--
-- Name: menu_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.menu_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: menu_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.menu_id_seq OWNED BY public.menu.id;


--
-- Name: pesanan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pesanan (
    id integer NOT NULL,
    user_id integer NOT NULL,
    toko_id integer NOT NULL,
    menu_id integer,
    nama_menu character varying(100) NOT NULL,
    harga_satuan integer NOT NULL,
    jumlah integer NOT NULL,
    total integer NOT NULL,
    status character varying(20) DEFAULT 'dipesan'::character varying NOT NULL,
    dibuat_pada timestamp with time zone DEFAULT now(),
    diambil_pada timestamp with time zone,
    batas_jual timestamp with time zone,
    hapus_pembeli boolean DEFAULT false,
    hapus_toko boolean DEFAULT false,
    CONSTRAINT pesanan_jumlah_check CHECK ((jumlah > 0))
);


--
-- Name: pesanan_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pesanan_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pesanan_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pesanan_id_seq OWNED BY public.pesanan.id;


--
-- Name: toko; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.toko (
    id integer NOT NULL,
    nama character varying(100) NOT NULL,
    alamat character varying(200),
    deskripsi text,
    latitude double precision,
    longitude double precision,
    pemilik_id integer,
    rating numeric(2,1) DEFAULT 0,
    kategori character varying(50),
    gambar text
);


--
-- Name: toko_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.toko_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: toko_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.toko_id_seq OWNED BY public.toko.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    name character varying(50) NOT NULL,
    email character varying(100) NOT NULL,
    password character varying(100) NOT NULL,
    foto text
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: menu id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.menu ALTER COLUMN id SET DEFAULT nextval('public.menu_id_seq'::regclass);


--
-- Name: pesanan id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan ALTER COLUMN id SET DEFAULT nextval('public.pesanan_id_seq'::regclass);


--
-- Name: toko id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toko ALTER COLUMN id SET DEFAULT nextval('public.toko_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: Store; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Store"  FROM stdin;
\.


--
-- Data for Name: menu; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.menu (id, toko_id, nama, harga, deskripsi, harga_normal, jam_ambil_mulai, jam_ambil_selesai, gambar, stok, batas_jual, aktif) FROM stdin;
6	6	gorengan	500	ada tahu, mendoan, dan bakwan	2000	\N	\N	/uploads/7bd3f2f7-54b5-4580-9c47-2365e7233111.jpg	10	2026-12-02 21:20:00+07	t
7	6	Sate usus	1000	masih ada banyak	1500	\N	\N	/uploads/16d9f5c7-2a23-44df-865b-c9a6e41cec78.jpg	8	2026-12-02 21:34:00+07	t
8	6	Nasi Kucing	3000	nasi kucing sambal pete, nasi kucing ayam suwiir, dan nasi kucing ikan teri	5000	\N	\N	/uploads/d4597740-2e17-4558-a729-d561991bd166.jpg	13	2026-12-02 22:20:00+07	t
9	7	pizza keju parut	14000	topping melimpah dan enak	25000	\N	\N	/uploads/816cd396-0acf-4d77-ae52-0cea1975ce56.jpg	7	2026-12-02 23:18:00+07	t
10	7	Pizza Keju mozarella	15000	topping melimpah dan lumer	30000	\N	\N	/uploads/c6a40531-169a-4495-8039-42d64f6a8ad5.jpg	6	2026-12-02 22:16:00+07	t
11	8	donat meses coklat	1500	lembut dan manis	4000	\N	\N	/uploads/2f0bfac5-ebb8-4b0f-b6c9-ba38300ddee1.jpg	16	2026-12-02 23:25:00+07	t
12	8	Roti Coklat Keju	5000	manis lembut dan gurih	9000	\N	\N	/uploads/9639ce57-15d7-42fc-beb2-e32147c18505.jpg	11	2026-12-02 22:27:00+07	t
13	9	Tempe Orek	3000	manis gurih	5000	\N	\N	/uploads/31550a23-eff7-4811-84c2-b60852bcf215.jpg	14	2026-12-02 22:32:00+07	t
14	9	Ikan Goreng	12000	Gurih dan Renyah	17000	\N	\N	/uploads/e755dca4-1505-4767-9be8-c81db4483c35.jpg	13	2026-12-02 23:33:00+07	t
15	9	Perkedel kentang	2000	nikmat dan lezat	4000	\N	\N	/uploads/f58237e0-a95e-42fe-b0e7-61e6648887a4.jpg	18	2026-12-02 12:34:00+07	t
\.


--
-- Data for Name: pesanan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pesanan (id, user_id, toko_id, menu_id, nama_menu, harga_satuan, jumlah, total, status, dibuat_pada, diambil_pada, batas_jual, hapus_pembeli, hapus_toko) FROM stdin;
\.


--
-- Data for Name: toko; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.toko (id, nama, alamat, deskripsi, latitude, longitude, pemilik_id, rating, kategori, gambar) FROM stdin;
6	Angkringan Udin Sukses	Gg. Ki Ageng Gribik No.10B, RT.5/RW.4, Sekaran, Kec. Gn. Pati, Kota Semarang, Jawa Tengah 50229	Angkringan sederhana yang menyajikan berbagai makanan dan minuman tradisional dengan harga terjangkau	-7.047440948460488	110.38949669353408	10	0.0	Angkringan	/uploads/41a88524-abea-41a1-a2ad-316bc7e17cef.jpg
7	Toko Pizza Galih	Gg. Lempeng Sari, Sekaran, Kec. Gn. Pati, Kota Semarang, Jawa Tengah 50229	Toko pizza yang menyajikan berbagai pilihan pizza dengan cita rasa lezat, topping melimpah	-7.0469058159473805	110.38965657008256	11	0.0	Toko Pizza	/uploads/5e36606a-d9ae-4871-bd65-0414b8638a7c.jpg
8	Nela bakery	Gg. Dahlia I No.1, RT.3/RW.4, Sekaran, Kec. Gn. Pati, Kota Semarang, Jawa Tengah	Nela bakery menyediakan berbagai pilihan roti dan kue yang dibuat dengan bahan berkualitas serta cita rasa lezat.	-7.045659898283173	110.39078371664576	12	0.0	toko roti	/uploads/184805b3-cfdb-4e48-a4eb-d2053646e3a5.jpg
9	Warung Makan Muner	Gg. Nangka Jl. Taman Siswa No.4, Sekaran, Kec. Gn. Pati, Kota Semarang, Jawa Tengah	Warung makan muner menyediakan berbagai pilihan makanan rumahan yang lezat	-7.052707375874948	110.39538197872487	13	0.0	Warung Makan	/uploads/68f11d4a-02a0-4eb3-abe0-2eddc06b9b9b.jpg
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, name, email, password, foto) FROM stdin;
1	maman racing	maman@gmail.com	$2b$10$dyn4wbSJ7CkxbYZpVbYaGOBXGhlaHBd0Nso37TqNn5F8/BYjPtwLu	\N
6	mamanricing34	mamantiga@gmail.com	$2b$10$b/duH1TCWKFNMf4qMkPQs.AmeoQXRSYXnjQhr6ya7Jd3hIazYMayu	\N
7	uke	uke@gmail.com	$2b$10$19sfeXa8/O3kbYoaNWlTM.oHIQUdA940UbD3tnXjgDMR/81u99N1i	\N
8	mumun	mumun@gmail.com	$2b$10$dd71GXKv1iiiXri7iifpleHi/6aP6TFJM/pmP4JVL47dRv9lFz0U6	\N
9	admin	admin@gmail.com	$2b$10$t5cHHrSgBrgOD9aWAR01re5gPwxVgwmt1BA7fLZMHi85bTwrvlaQ.	\N
10	udin	udin@gmail.com	$2b$10$tgCPTioqhuiKAx7SOcKg5O/Bp3z7XsIiRpKW99jB218Uew1SCEpbW	\N
11	galih	galih@gmail.com	$2b$10$hIytdRdlIuwgnnjgHAUhP.9KMJAjn5GM265Owlv5p3ptQOJQDz9ka	\N
12	nela	nela@gmail.com	$2b$10$DmUOZJ6rJ2JLJVyyBUz0Eum9T49A1EiTSMuA0S2/s59HwohJbvTp.	\N
13	muner	muner@gmail.com	$2b$10$p2/Pa5tmRW9j3.TK7Go9reRmsEQyUp.qFaOkClDH.WrN3zrUhqf56	\N
\.


--
-- Name: menu_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.menu_id_seq', 15, true);


--
-- Name: pesanan_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pesanan_id_seq', 2, true);


--
-- Name: toko_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.toko_id_seq', 9, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 13, true);


--
-- Name: menu menu_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.menu
    ADD CONSTRAINT menu_pkey PRIMARY KEY (id);


--
-- Name: pesanan pesanan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT pesanan_pkey PRIMARY KEY (id);


--
-- Name: toko toko_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toko
    ADD CONSTRAINT toko_pkey PRIMARY KEY (id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_password_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_password_key UNIQUE (password);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: menu menu_toko_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.menu
    ADD CONSTRAINT menu_toko_id_fkey FOREIGN KEY (toko_id) REFERENCES public.toko(id) ON DELETE CASCADE;


--
-- Name: pesanan pesanan_menu_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT pesanan_menu_id_fkey FOREIGN KEY (menu_id) REFERENCES public.menu(id) ON DELETE SET NULL;


--
-- Name: pesanan pesanan_toko_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT pesanan_toko_id_fkey FOREIGN KEY (toko_id) REFERENCES public.toko(id) ON DELETE CASCADE;


--
-- Name: pesanan pesanan_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT pesanan_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: toko toko_pemilik_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toko
    ADD CONSTRAINT toko_pemilik_id_fkey FOREIGN KEY (pemilik_id) REFERENCES public.users(id);


--
-- PostgreSQL database dump complete
--

\unrestrict MXhCaWLVMGwIScWivTGJNRsuaf9HupATEMaskAAe4CmWpK5AdTsyBE9x4IUjUy3

