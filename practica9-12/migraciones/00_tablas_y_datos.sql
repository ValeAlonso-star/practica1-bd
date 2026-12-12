--
-- PostgreSQL database dump
--

\restrict dJkypgDRMZHLHDTfrxsCo2i34WlrfigexncHV6qzZM3mVf1duLhmBRu6Hmme2cn

-- Dumped from database version 16.15 (Debian 16.15-1.pgdg13+2)
-- Dumped by pg_dump version 16.15 (Debian 16.15-1.pgdg13+2)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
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
-- Name: cliente_3fn; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cliente_3fn (
    idcliente integer NOT NULL,
    nombre_cliente character varying(100) NOT NULL,
    correo_cliente character varying(120) NOT NULL,
    apellidos_cliente character varying(120),
    telefono_cliente character varying(30)
);


ALTER TABLE public.cliente_3fn OWNER TO postgres;

--
-- Name: cliente_3fn_idcliente_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cliente_3fn_idcliente_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cliente_3fn_idcliente_seq OWNER TO postgres;

--
-- Name: cliente_3fn_idcliente_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cliente_3fn_idcliente_seq OWNED BY public.cliente_3fn.idcliente;


--
-- Name: detalle_venta_3fn; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.detalle_venta_3fn (
    id_renglon integer NOT NULL,
    idventa integer NOT NULL,
    idproducto integer NOT NULL,
    cantidad integer NOT NULL,
    precio_unitario numeric(10,2) NOT NULL,
    CONSTRAINT detalle_venta_3fn_cantidad_check CHECK ((cantidad > 0)),
    CONSTRAINT detalle_venta_3fn_precio_unitario_check CHECK ((precio_unitario >= (0)::numeric))
);


ALTER TABLE public.detalle_venta_3fn OWNER TO postgres;

--
-- Name: producto_3fn; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.producto_3fn (
    idproducto integer NOT NULL,
    nombre_producto character varying(100) NOT NULL,
    color_producto character varying(40) NOT NULL
);


ALTER TABLE public.producto_3fn OWNER TO postgres;

--
-- Name: venta_3fn; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.venta_3fn (
    idventa integer NOT NULL,
    fecha date NOT NULL,
    idcliente integer NOT NULL
);


ALTER TABLE public.venta_3fn OWNER TO postgres;

--
-- Name: cliente_3fn idcliente; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cliente_3fn ALTER COLUMN idcliente SET DEFAULT nextval('public.cliente_3fn_idcliente_seq'::regclass);


--
-- Name: cliente_3fn cliente_3fn_correo_cliente_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cliente_3fn
    ADD CONSTRAINT cliente_3fn_correo_cliente_key UNIQUE (correo_cliente);


--
-- Name: cliente_3fn cliente_3fn_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cliente_3fn
    ADD CONSTRAINT cliente_3fn_pkey PRIMARY KEY (idcliente);


--
-- Name: detalle_venta_3fn detalle_venta_3fn_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_venta_3fn
    ADD CONSTRAINT detalle_venta_3fn_pkey PRIMARY KEY (id_renglon);


--
-- Name: producto_3fn producto_3fn_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.producto_3fn
    ADD CONSTRAINT producto_3fn_pkey PRIMARY KEY (idproducto);


--
-- Name: venta_3fn venta_3fn_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.venta_3fn
    ADD CONSTRAINT venta_3fn_pkey PRIMARY KEY (idventa);


--
-- Name: detalle_venta_3fn detalle_venta_3fn_idproducto_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_venta_3fn
    ADD CONSTRAINT detalle_venta_3fn_idproducto_fkey FOREIGN KEY (idproducto) REFERENCES public.producto_3fn(idproducto);


--
-- Name: detalle_venta_3fn detalle_venta_3fn_idventa_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_venta_3fn
    ADD CONSTRAINT detalle_venta_3fn_idventa_fkey FOREIGN KEY (idventa) REFERENCES public.venta_3fn(idventa);


--
-- Name: venta_3fn venta_3fn_idcliente_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.venta_3fn
    ADD CONSTRAINT venta_3fn_idcliente_fkey FOREIGN KEY (idcliente) REFERENCES public.cliente_3fn(idcliente);


--
-- PostgreSQL database dump complete
--

\unrestrict dJkypgDRMZHLHDTfrxsCo2i34WlrfigexncHV6qzZM3mVf1duLhmBRu6Hmme2cn

--
-- PostgreSQL database dump
--

\restrict 0mjsqHfbDI4FZTlxY5ORomuy4YtW0dXgl8c7mxIdkampAcKihG8Da0xdHVNmuHz

-- Dumped from database version 16.15 (Debian 16.15-1.pgdg13+2)
-- Dumped by pg_dump version 16.15 (Debian 16.15-1.pgdg13+2)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Data for Name: cliente_3fn; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.cliente_3fn VALUES (1, 'Valeria Alonso', 'valeria.alonso@ejemplo.com', NULL, NULL);
INSERT INTO public.cliente_3fn VALUES (2, 'Sof??a Mendoza', 'sofia.mendoza@ejemplo.com', NULL, NULL);
INSERT INTO public.cliente_3fn VALUES (3, 'Elide', 'valechimmy@gmail.com', NULL, NULL);
INSERT INTO public.cliente_3fn VALUES (4, 'Adela', 'penita18@gmail.com', NULL, NULL);
INSERT INTO public.cliente_3fn VALUES (5, 'Neftali', 'netfali8@gmail.com', NULL, NULL);
INSERT INTO public.cliente_3fn VALUES (6, 'Irvin', 'irvinmtz2110@gmail.com', NULL, NULL);
INSERT INTO public.cliente_3fn VALUES (7, 'Yasuri', 'yasurita13@gmail.com', NULL, NULL);
INSERT INTO public.cliente_3fn VALUES (9, 'David', 'penitavale18@gmail.com', 'Gonzalez', '5573508315');
INSERT INTO public.cliente_3fn VALUES (10, 'Evelyn', 'evelynperez2608@gmail.come', 'Perez', '5531749108');


--
-- Data for Name: producto_3fn; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.producto_3fn VALUES (10, 'Blusa Satinada', 'Negro');
INSERT INTO public.producto_3fn VALUES (12, 'Cargo Denim', 'Azul');


--
-- Data for Name: venta_3fn; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.venta_3fn VALUES (101, '2026-11-10', 1);
INSERT INTO public.venta_3fn VALUES (102, '2026-11-12', 2);


--
-- Data for Name: detalle_venta_3fn; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.detalle_venta_3fn VALUES (1, 101, 10, 1, 450.00);
INSERT INTO public.detalle_venta_3fn VALUES (2, 101, 12, 1, 780.00);
INSERT INTO public.detalle_venta_3fn VALUES (3, 102, 10, 2, 450.00);


--
-- Name: cliente_3fn_idcliente_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cliente_3fn_idcliente_seq', 10, true);


--
-- PostgreSQL database dump complete
--

\unrestrict 0mjsqHfbDI4FZTlxY5ORomuy4YtW0dXgl8c7mxIdkampAcKihG8Da0xdHVNmuHz

