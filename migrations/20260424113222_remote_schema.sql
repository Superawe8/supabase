drop extension if exists "pg_net";


  create table "public"."editoriales" (
    "id" bigint generated always as identity not null,
    "nombre" text not null
      );



  create table "public"."estados" (
    "id" bigint generated always as identity not null,
    "nombre" text not null
      );



  create table "public"."idiomas" (
    "id" bigint generated always as identity not null,
    "nombre" text not null
      );



  create table "public"."manga_colecciones" (
    "id" bigint generated always as identity not null,
    "nombre" text not null,
    "tipo" text,
    "anio_publicacion" integer,
    "descripcion" text,
    "orden" integer,
    "created_at" timestamp with time zone default now()
      );


alter table "public"."manga_colecciones" enable row level security;


  create table "public"."manga_items" (
    "id" bigint generated always as identity not null,
    "nombre" text not null,
    "numero" integer,
    "n_coleccion" integer,
    "disponible" boolean default true,
    "coleccion_id" bigint,
    "editorial_id" bigint,
    "idioma_id" bigint,
    "pais_id" bigint,
    "estado_id" bigint,
    "fecha_publicacion" date,
    "fecha_compra" date,
    "precio_original" numeric(10,2),
    "precio_compra" numeric(10,2),
    "precio_mercado" numeric(10,2),
    "cover" text,
    "notas" text,
    "created_at" timestamp with time zone default now()
      );


alter table "public"."manga_items" enable row level security;


  create table "public"."paises" (
    "id" bigint generated always as identity not null,
    "nombre" text not null
      );


CREATE UNIQUE INDEX editoriales_nombre_key ON public.editoriales USING btree (nombre);

CREATE UNIQUE INDEX editoriales_pkey ON public.editoriales USING btree (id);

CREATE UNIQUE INDEX estados_nombre_key ON public.estados USING btree (nombre);

CREATE UNIQUE INDEX estados_pkey ON public.estados USING btree (id);

CREATE UNIQUE INDEX idiomas_nombre_key ON public.idiomas USING btree (nombre);

CREATE UNIQUE INDEX idiomas_pkey ON public.idiomas USING btree (id);

CREATE INDEX idx_manga_items_coleccion ON public.manga_items USING btree (coleccion_id);

CREATE INDEX idx_manga_items_editorial ON public.manga_items USING btree (editorial_id);

CREATE INDEX idx_manga_items_estado ON public.manga_items USING btree (estado_id);

CREATE INDEX idx_manga_items_numero ON public.manga_items USING btree (numero);

CREATE UNIQUE INDEX manga_colecciones_nombre_key ON public.manga_colecciones USING btree (nombre);

CREATE UNIQUE INDEX manga_colecciones_pkey ON public.manga_colecciones USING btree (id);

CREATE UNIQUE INDEX manga_items_pkey ON public.manga_items USING btree (id);

CREATE UNIQUE INDEX paises_nombre_key ON public.paises USING btree (nombre);

CREATE UNIQUE INDEX paises_pkey ON public.paises USING btree (id);

alter table "public"."editoriales" add constraint "editoriales_pkey" PRIMARY KEY using index "editoriales_pkey";

alter table "public"."estados" add constraint "estados_pkey" PRIMARY KEY using index "estados_pkey";

alter table "public"."idiomas" add constraint "idiomas_pkey" PRIMARY KEY using index "idiomas_pkey";

alter table "public"."manga_colecciones" add constraint "manga_colecciones_pkey" PRIMARY KEY using index "manga_colecciones_pkey";

alter table "public"."manga_items" add constraint "manga_items_pkey" PRIMARY KEY using index "manga_items_pkey";

alter table "public"."paises" add constraint "paises_pkey" PRIMARY KEY using index "paises_pkey";

alter table "public"."editoriales" add constraint "editoriales_nombre_key" UNIQUE using index "editoriales_nombre_key";

alter table "public"."estados" add constraint "estados_nombre_key" UNIQUE using index "estados_nombre_key";

alter table "public"."idiomas" add constraint "idiomas_nombre_key" UNIQUE using index "idiomas_nombre_key";

alter table "public"."manga_colecciones" add constraint "manga_colecciones_nombre_key" UNIQUE using index "manga_colecciones_nombre_key";

alter table "public"."manga_items" add constraint "manga_items_coleccion_id_fkey" FOREIGN KEY (coleccion_id) REFERENCES public.manga_colecciones(id) ON DELETE SET NULL not valid;

alter table "public"."manga_items" validate constraint "manga_items_coleccion_id_fkey";

alter table "public"."manga_items" add constraint "manga_items_editorial_id_fkey" FOREIGN KEY (editorial_id) REFERENCES public.editoriales(id) ON DELETE SET NULL not valid;

alter table "public"."manga_items" validate constraint "manga_items_editorial_id_fkey";

alter table "public"."manga_items" add constraint "manga_items_estado_id_fkey" FOREIGN KEY (estado_id) REFERENCES public.estados(id) ON DELETE SET NULL not valid;

alter table "public"."manga_items" validate constraint "manga_items_estado_id_fkey";

alter table "public"."manga_items" add constraint "manga_items_idioma_id_fkey" FOREIGN KEY (idioma_id) REFERENCES public.idiomas(id) ON DELETE SET NULL not valid;

alter table "public"."manga_items" validate constraint "manga_items_idioma_id_fkey";

alter table "public"."manga_items" add constraint "manga_items_pais_id_fkey" FOREIGN KEY (pais_id) REFERENCES public.paises(id) ON DELETE SET NULL not valid;

alter table "public"."manga_items" validate constraint "manga_items_pais_id_fkey";

alter table "public"."paises" add constraint "paises_nombre_key" UNIQUE using index "paises_nombre_key";

set check_function_bodies = off;

create or replace view "public"."manga_colecciones_resumen" as  SELECT c.id,
    c.nombre,
    c.tipo,
    c.anio_publicacion,
    c.descripcion,
    c.orden,
    count(m.id) AS total_tomos,
    COALESCE(sum(m.precio_compra), (0)::numeric) AS coste_total,
    COALESCE(sum(m.precio_original), (0)::numeric) AS precio_portada_total
   FROM (public.manga_colecciones c
     LEFT JOIN public.manga_items m ON ((m.coleccion_id = c.id)))
  GROUP BY c.id, c.nombre, c.tipo, c.anio_publicacion, c.descripcion, c.orden
  ORDER BY COALESCE(c.orden, 9999), c.nombre;


create or replace view "public"."manga_items_public" as  SELECT i.id,
    i.nombre,
    i.numero,
    i.n_coleccion,
    i.disponible,
    c.nombre AS coleccion,
    c.tipo AS coleccion_tipo,
    c.anio_publicacion AS coleccion_anio,
    e.nombre AS editorial,
    idi.nombre AS idioma,
    p.nombre AS pais,
    es.nombre AS estado,
    i.fecha_publicacion,
    i.fecha_compra,
    i.precio_original,
    i.precio_compra,
    i.precio_mercado,
    i.cover,
    i.notas,
    i.created_at
   FROM (((((public.manga_items i
     LEFT JOIN public.manga_colecciones c ON ((c.id = i.coleccion_id)))
     LEFT JOIN public.editoriales e ON ((e.id = i.editorial_id)))
     LEFT JOIN public.idiomas idi ON ((idi.id = i.idioma_id)))
     LEFT JOIN public.paises p ON ((p.id = i.pais_id)))
     LEFT JOIN public.estados es ON ((es.id = i.estado_id)));


CREATE OR REPLACE FUNCTION public.set_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN NEW.updated_at = NOW(); RETURN NEW; END $function$
;

create or replace view "public"."manga_colecciones_public" as  SELECT id,
    nombre,
    NULL::text AS portada_url,
    NULL::integer AS total_tomos,
    ( SELECT (count(*))::integer AS count
           FROM public.manga_items mi
          WHERE (mi.n_coleccion = r.id)) AS tomos_publicados,
    ( SELECT e.nombre
           FROM (public.manga_items mi
             JOIN public.editoriales e ON ((e.id = mi.editorial_id)))
          WHERE (mi.n_coleccion = r.id)
          ORDER BY mi.numero, mi.id
         LIMIT 1) AS editorial
   FROM public.manga_colecciones_resumen r;


grant delete on table "public"."editoriales" to "anon";

grant insert on table "public"."editoriales" to "anon";

grant references on table "public"."editoriales" to "anon";

grant select on table "public"."editoriales" to "anon";

grant trigger on table "public"."editoriales" to "anon";

grant truncate on table "public"."editoriales" to "anon";

grant update on table "public"."editoriales" to "anon";

grant delete on table "public"."editoriales" to "authenticated";

grant insert on table "public"."editoriales" to "authenticated";

grant references on table "public"."editoriales" to "authenticated";

grant select on table "public"."editoriales" to "authenticated";

grant trigger on table "public"."editoriales" to "authenticated";

grant truncate on table "public"."editoriales" to "authenticated";

grant update on table "public"."editoriales" to "authenticated";

grant delete on table "public"."editoriales" to "service_role";

grant insert on table "public"."editoriales" to "service_role";

grant references on table "public"."editoriales" to "service_role";

grant select on table "public"."editoriales" to "service_role";

grant trigger on table "public"."editoriales" to "service_role";

grant truncate on table "public"."editoriales" to "service_role";

grant update on table "public"."editoriales" to "service_role";

grant delete on table "public"."estados" to "anon";

grant insert on table "public"."estados" to "anon";

grant references on table "public"."estados" to "anon";

grant select on table "public"."estados" to "anon";

grant trigger on table "public"."estados" to "anon";

grant truncate on table "public"."estados" to "anon";

grant update on table "public"."estados" to "anon";

grant delete on table "public"."estados" to "authenticated";

grant insert on table "public"."estados" to "authenticated";

grant references on table "public"."estados" to "authenticated";

grant select on table "public"."estados" to "authenticated";

grant trigger on table "public"."estados" to "authenticated";

grant truncate on table "public"."estados" to "authenticated";

grant update on table "public"."estados" to "authenticated";

grant delete on table "public"."estados" to "service_role";

grant insert on table "public"."estados" to "service_role";

grant references on table "public"."estados" to "service_role";

grant select on table "public"."estados" to "service_role";

grant trigger on table "public"."estados" to "service_role";

grant truncate on table "public"."estados" to "service_role";

grant update on table "public"."estados" to "service_role";

grant delete on table "public"."idiomas" to "anon";

grant insert on table "public"."idiomas" to "anon";

grant references on table "public"."idiomas" to "anon";

grant select on table "public"."idiomas" to "anon";

grant trigger on table "public"."idiomas" to "anon";

grant truncate on table "public"."idiomas" to "anon";

grant update on table "public"."idiomas" to "anon";

grant delete on table "public"."idiomas" to "authenticated";

grant insert on table "public"."idiomas" to "authenticated";

grant references on table "public"."idiomas" to "authenticated";

grant select on table "public"."idiomas" to "authenticated";

grant trigger on table "public"."idiomas" to "authenticated";

grant truncate on table "public"."idiomas" to "authenticated";

grant update on table "public"."idiomas" to "authenticated";

grant delete on table "public"."idiomas" to "service_role";

grant insert on table "public"."idiomas" to "service_role";

grant references on table "public"."idiomas" to "service_role";

grant select on table "public"."idiomas" to "service_role";

grant trigger on table "public"."idiomas" to "service_role";

grant truncate on table "public"."idiomas" to "service_role";

grant update on table "public"."idiomas" to "service_role";

grant delete on table "public"."manga_colecciones" to "anon";

grant insert on table "public"."manga_colecciones" to "anon";

grant references on table "public"."manga_colecciones" to "anon";

grant select on table "public"."manga_colecciones" to "anon";

grant trigger on table "public"."manga_colecciones" to "anon";

grant truncate on table "public"."manga_colecciones" to "anon";

grant update on table "public"."manga_colecciones" to "anon";

grant delete on table "public"."manga_colecciones" to "authenticated";

grant insert on table "public"."manga_colecciones" to "authenticated";

grant references on table "public"."manga_colecciones" to "authenticated";

grant select on table "public"."manga_colecciones" to "authenticated";

grant trigger on table "public"."manga_colecciones" to "authenticated";

grant truncate on table "public"."manga_colecciones" to "authenticated";

grant update on table "public"."manga_colecciones" to "authenticated";

grant delete on table "public"."manga_colecciones" to "service_role";

grant insert on table "public"."manga_colecciones" to "service_role";

grant references on table "public"."manga_colecciones" to "service_role";

grant select on table "public"."manga_colecciones" to "service_role";

grant trigger on table "public"."manga_colecciones" to "service_role";

grant truncate on table "public"."manga_colecciones" to "service_role";

grant update on table "public"."manga_colecciones" to "service_role";

grant delete on table "public"."manga_items" to "anon";

grant insert on table "public"."manga_items" to "anon";

grant references on table "public"."manga_items" to "anon";

grant select on table "public"."manga_items" to "anon";

grant trigger on table "public"."manga_items" to "anon";

grant truncate on table "public"."manga_items" to "anon";

grant update on table "public"."manga_items" to "anon";

grant delete on table "public"."manga_items" to "authenticated";

grant insert on table "public"."manga_items" to "authenticated";

grant references on table "public"."manga_items" to "authenticated";

grant select on table "public"."manga_items" to "authenticated";

grant trigger on table "public"."manga_items" to "authenticated";

grant truncate on table "public"."manga_items" to "authenticated";

grant update on table "public"."manga_items" to "authenticated";

grant delete on table "public"."manga_items" to "service_role";

grant insert on table "public"."manga_items" to "service_role";

grant references on table "public"."manga_items" to "service_role";

grant select on table "public"."manga_items" to "service_role";

grant trigger on table "public"."manga_items" to "service_role";

grant truncate on table "public"."manga_items" to "service_role";

grant update on table "public"."manga_items" to "service_role";

grant delete on table "public"."paises" to "anon";

grant insert on table "public"."paises" to "anon";

grant references on table "public"."paises" to "anon";

grant select on table "public"."paises" to "anon";

grant trigger on table "public"."paises" to "anon";

grant truncate on table "public"."paises" to "anon";

grant update on table "public"."paises" to "anon";

grant delete on table "public"."paises" to "authenticated";

grant insert on table "public"."paises" to "authenticated";

grant references on table "public"."paises" to "authenticated";

grant select on table "public"."paises" to "authenticated";

grant trigger on table "public"."paises" to "authenticated";

grant truncate on table "public"."paises" to "authenticated";

grant update on table "public"."paises" to "authenticated";

grant delete on table "public"."paises" to "service_role";

grant insert on table "public"."paises" to "service_role";

grant references on table "public"."paises" to "service_role";

grant select on table "public"."paises" to "service_role";

grant trigger on table "public"."paises" to "service_role";

grant truncate on table "public"."paises" to "service_role";

grant update on table "public"."paises" to "service_role";


  create policy "Public read manga_colecciones"
  on "public"."manga_colecciones"
  as permissive
  for select
  to anon
using (true);



  create policy "Anon read manga_items"
  on "public"."manga_items"
  as permissive
  for select
  to public
using (true);



  create policy "Public read manga_items"
  on "public"."manga_items"
  as permissive
  for select
  to anon
using (true);



