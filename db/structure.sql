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
-- Name: enforce_session_attendance_capacity(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.enforce_session_attendance_capacity() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
  session_capacity integer;
BEGIN
  SELECT capacity INTO session_capacity
  FROM sessions
  WHERE id = NEW.session_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN NEW;
  END IF;

  IF (
    SELECT COUNT(*)
    FROM session_attendances
    WHERE session_id = NEW.session_id AND id <> NEW.id
  ) >= session_capacity THEN
    RAISE EXCEPTION 'Session % is full', NEW.session_id
      USING ERRCODE = '23514', CONSTRAINT = 'session_attendances_capacity';
  END IF;

  RETURN NEW;
END;
$$;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: admins; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admins (
    id bigint NOT NULL,
    email character varying NOT NULL,
    password_digest character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: admins_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.admins_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: admins_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.admins_id_seq OWNED BY public.admins.id;


--
-- Name: ar_internal_metadata; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ar_internal_metadata (
    key character varying NOT NULL,
    value character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: availability_windows; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.availability_windows (
    id bigint NOT NULL,
    starts_at timestamp(6) without time zone NOT NULL,
    ends_at timestamp(6) without time zone NOT NULL,
    trainer_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT availability_windows_valid_interval CHECK ((ends_at > starts_at))
);


--
-- Name: availability_windows_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.availability_windows_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: availability_windows_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.availability_windows_id_seq OWNED BY public.availability_windows.id;


--
-- Name: members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.members (
    id bigint NOT NULL,
    email character varying NOT NULL,
    password_digest character varying NOT NULL,
    name character varying NOT NULL,
    dob date NOT NULL,
    gender character varying,
    phone character varying,
    height numeric,
    weight numeric,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: session_attendances; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.session_attendances (
    id bigint NOT NULL,
    session_id bigint NOT NULL,
    member_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sessions (
    id bigint NOT NULL,
    capacity integer NOT NULL,
    genre character varying NOT NULL,
    name character varying NOT NULL,
    admin_id bigint,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    trainer_id bigint NOT NULL,
    room_id bigint NOT NULL,
    starts_at timestamp(6) without time zone NOT NULL,
    ends_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT sessions_group_requires_admin CHECK ((((genre)::text <> 'group'::text) OR (admin_id IS NOT NULL))),
    CONSTRAINT sessions_positive_capacity CHECK ((capacity > 0)),
    CONSTRAINT sessions_valid_genre CHECK (((genre)::text = ANY (ARRAY[('personal'::character varying)::text, ('group'::character varying)::text]))),
    CONSTRAINT sessions_valid_interval CHECK ((ends_at > starts_at))
);


--
-- Name: member_dashboard_summaries; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.member_dashboard_summaries AS
 SELECT members.id AS member_id,
    count(sessions.id) FILTER (WHERE (((sessions.genre)::text = 'group'::text) AND (sessions.ends_at <= (CURRENT_TIMESTAMP AT TIME ZONE 'UTC'::text)))) AS past_group_classes,
    count(sessions.id) FILTER (WHERE (sessions.starts_at >= (CURRENT_TIMESTAMP AT TIME ZONE 'UTC'::text))) AS upcoming_sessions
   FROM ((public.members
     LEFT JOIN public.session_attendances ON ((session_attendances.member_id = members.id)))
     LEFT JOIN public.sessions ON ((sessions.id = session_attendances.session_id)))
  GROUP BY members.id;


--
-- Name: members_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.members_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: members_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.members_id_seq OWNED BY public.members.id;


--
-- Name: rooms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rooms (
    id bigint NOT NULL,
    name character varying NOT NULL,
    capacity integer NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT rooms_positive_capacity CHECK ((capacity > 0))
);


--
-- Name: rooms_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rooms_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rooms_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rooms_id_seq OWNED BY public.rooms.id;


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    version character varying NOT NULL
);


--
-- Name: session_attendances_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.session_attendances_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: session_attendances_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.session_attendances_id_seq OWNED BY public.session_attendances.id;


--
-- Name: sessions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sessions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sessions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sessions_id_seq OWNED BY public.sessions.id;


--
-- Name: trainers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trainers (
    id bigint NOT NULL,
    email character varying NOT NULL,
    password_digest character varying NOT NULL,
    name character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: trainers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.trainers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: trainers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.trainers_id_seq OWNED BY public.trainers.id;


--
-- Name: admins id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admins ALTER COLUMN id SET DEFAULT nextval('public.admins_id_seq'::regclass);


--
-- Name: availability_windows id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.availability_windows ALTER COLUMN id SET DEFAULT nextval('public.availability_windows_id_seq'::regclass);


--
-- Name: members id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.members ALTER COLUMN id SET DEFAULT nextval('public.members_id_seq'::regclass);


--
-- Name: rooms id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rooms ALTER COLUMN id SET DEFAULT nextval('public.rooms_id_seq'::regclass);


--
-- Name: session_attendances id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.session_attendances ALTER COLUMN id SET DEFAULT nextval('public.session_attendances_id_seq'::regclass);


--
-- Name: sessions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions ALTER COLUMN id SET DEFAULT nextval('public.sessions_id_seq'::regclass);


--
-- Name: trainers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trainers ALTER COLUMN id SET DEFAULT nextval('public.trainers_id_seq'::regclass);


--
-- Name: admins admins_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admins
    ADD CONSTRAINT admins_pkey PRIMARY KEY (id);


--
-- Name: ar_internal_metadata ar_internal_metadata_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ar_internal_metadata
    ADD CONSTRAINT ar_internal_metadata_pkey PRIMARY KEY (key);


--
-- Name: availability_windows availability_windows_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.availability_windows
    ADD CONSTRAINT availability_windows_pkey PRIMARY KEY (id);


--
-- Name: members members_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.members
    ADD CONSTRAINT members_pkey PRIMARY KEY (id);


--
-- Name: rooms rooms_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rooms
    ADD CONSTRAINT rooms_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: session_attendances session_attendances_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.session_attendances
    ADD CONSTRAINT session_attendances_pkey PRIMARY KEY (id);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: trainers trainers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trainers
    ADD CONSTRAINT trainers_pkey PRIMARY KEY (id);


--
-- Name: index_admins_on_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_admins_on_email ON public.admins USING btree (email);


--
-- Name: index_availability_windows_on_trainer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_availability_windows_on_trainer_id ON public.availability_windows USING btree (trainer_id);


--
-- Name: index_members_on_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_members_on_email ON public.members USING btree (email);


--
-- Name: index_rooms_on_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_rooms_on_name ON public.rooms USING btree (name);


--
-- Name: index_session_attendances_on_member_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_session_attendances_on_member_id ON public.session_attendances USING btree (member_id);


--
-- Name: index_session_attendances_on_member_id_and_session_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_session_attendances_on_member_id_and_session_id ON public.session_attendances USING btree (member_id, session_id);


--
-- Name: index_session_attendances_on_session_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_session_attendances_on_session_id ON public.session_attendances USING btree (session_id);


--
-- Name: index_sessions_on_admin_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_sessions_on_admin_id ON public.sessions USING btree (admin_id);


--
-- Name: index_sessions_on_room_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_sessions_on_room_id ON public.sessions USING btree (room_id);


--
-- Name: index_sessions_on_trainer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_sessions_on_trainer_id ON public.sessions USING btree (trainer_id);


--
-- Name: index_trainers_on_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_trainers_on_email ON public.trainers USING btree (email);


--
-- Name: session_attendances session_attendances_capacity; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER session_attendances_capacity BEFORE INSERT OR UPDATE OF session_id ON public.session_attendances FOR EACH ROW EXECUTE FUNCTION public.enforce_session_attendance_capacity();


--
-- Name: sessions fk_rails_0857001acd; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT fk_rails_0857001acd FOREIGN KEY (trainer_id) REFERENCES public.trainers(id);


--
-- Name: sessions fk_rails_5e673a42e0; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT fk_rails_5e673a42e0 FOREIGN KEY (admin_id) REFERENCES public.admins(id);


--
-- Name: availability_windows fk_rails_709f84b263; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.availability_windows
    ADD CONSTRAINT fk_rails_709f84b263 FOREIGN KEY (trainer_id) REFERENCES public.trainers(id);


--
-- Name: session_attendances fk_rails_75c2cc900d; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.session_attendances
    ADD CONSTRAINT fk_rails_75c2cc900d FOREIGN KEY (member_id) REFERENCES public.members(id);


--
-- Name: sessions fk_rails_949519d54c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT fk_rails_949519d54c FOREIGN KEY (room_id) REFERENCES public.rooms(id);


--
-- Name: session_attendances fk_rails_a54ffa9f8a; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.session_attendances
    ADD CONSTRAINT fk_rails_a54ffa9f8a FOREIGN KEY (session_id) REFERENCES public.sessions(id);


--
-- PostgreSQL database dump complete
--

SET search_path TO "$user", public;

INSERT INTO "schema_migrations" (version) VALUES
('20261208143500'),
('20261208143400'),
('20261205023000'),
('20261205022836'),
('20261205021230'),
('20261205020421'),
('20261205020314'),
('20261205015408'),
('20261205015407'),
('20261205015406'),
('20261205015405'),
('20261204215734'),
('20261204215021'),
('20261204214906'),
('20261204203859'),
('20261203022214'),
('20261203013733'),
('20261203013609'),
('20261203013430'),
('20261203012908'),
('20261203012838'),
('20261203012649'),
('20261203012411'),
('20261203011916'),
('20261203011840'),
('20261203011209'),
('20261203005103');

