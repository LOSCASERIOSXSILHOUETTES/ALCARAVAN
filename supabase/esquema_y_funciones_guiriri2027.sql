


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


COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE EXTENSION IF NOT EXISTS "pg_stat_statements" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "supabase_vault" WITH SCHEMA "vault";






CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA "extensions";






CREATE OR REPLACE FUNCTION "public"."rls_auto_enable"() RETURNS "event_trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'pg_catalog'
    AS $$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$$;


ALTER FUNCTION "public"."rls_auto_enable"() OWNER TO "postgres";

SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."hacienda_actividades_locat" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "codigo" "text" NOT NULL,
    "categoria" "text" NOT NULL,
    "nombre" "text" NOT NULL,
    "alicuota" numeric(6,4) DEFAULT 0.0100 NOT NULL,
    "minimo_tcmmv" numeric(6,2) DEFAULT 0.30 NOT NULL,
    "activo" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_actividades_locat" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_carrusel" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "tag" "text",
    "titulo" "text" NOT NULL,
    "descripcion" "text",
    "btn_texto" "text",
    "btn_icono" "text",
    "btn_enlace" "text",
    "badge_bg" "text",
    "gradient" "text",
    "icon" "text",
    "imagen_url" "text",
    "activo" boolean DEFAULT true,
    "orden" integer DEFAULT 1,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_carrusel" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_conciliacion" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "cuenta_id" "text",
    "fecha" "date" NOT NULL,
    "saldo_inicial" numeric(18,2) DEFAULT 0.00,
    "total_ingresos" numeric(18,2) DEFAULT 0.00,
    "total_egresos" numeric(18,2) DEFAULT 0.00,
    "saldo_final" numeric(18,2) DEFAULT 0.00,
    "estado" "text" DEFAULT 'conciliado'::"text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_conciliacion" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_conciliacion_desglose" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "conciliacion_id" "text",
    "cuenta_id" "text",
    "fecha" "date" NOT NULL,
    "tipo" "text" NOT NULL,
    "referencia" "text",
    "descripcion" "text",
    "monto" numeric(18,2) DEFAULT 0.00 NOT NULL,
    "pago_id" "text",
    "categoria" "text",
    "estado" "text" DEFAULT 'conciliado'::"text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_conciliacion_desglose" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_contribuyentes" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "rif" "text" NOT NULL,
    "razon_social" "text" NOT NULL,
    "denominacion_comercial" "text",
    "tipo_persona" "text" DEFAULT 'juridica'::"text" NOT NULL,
    "correo" "text" NOT NULL,
    "telefono" "text",
    "direccion_fiscal" "text" NOT NULL,
    "representante_legal" "text",
    "representante_cedula" "text",
    "acta_constitutiva_url" "text",
    "fotos_local" "jsonb" DEFAULT '[]'::"jsonb",
    "estado" "text" DEFAULT 'activo'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "clave" "text"
);


ALTER TABLE "public"."hacienda_contribuyentes" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_cuentas" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "banco" "text" NOT NULL,
    "numero" "text" NOT NULL,
    "tipo" "text" DEFAULT 'Corriente'::"text",
    "concepto" "text",
    "saldo_inicial" numeric(18,2) DEFAULT 0.00,
    "saldo_actual" numeric(18,2) DEFAULT 0.00,
    "estado" "text" DEFAULT 'activa'::"text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_cuentas" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_declaraciones" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "contribuyente_id" "text" NOT NULL,
    "patente_id" "text" NOT NULL,
    "anio" integer NOT NULL,
    "mes" integer NOT NULL,
    "base_imponible_bs" numeric(18,2) DEFAULT 0.00,
    "alicuota_aplicada" numeric(6,4) DEFAULT 0.0000,
    "impuesto_alicuota_bs" numeric(18,2) DEFAULT 0.00,
    "minimo_tributable_bs" numeric(18,2) DEFAULT 0.00,
    "impuesto_determinado_bs" numeric(18,2) DEFAULT 0.00,
    "tasa_bcv_aplicada" numeric(12,4) DEFAULT 0.0000,
    "estado" "text" DEFAULT 'declarada'::"text" NOT NULL,
    "fecha_declaracion" timestamp with time zone DEFAULT "now"(),
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "monto_pagado_bs" numeric(18,2) DEFAULT 0.00,
    "saldo_pendiente_bs" numeric(18,2) DEFAULT 0.00
);


ALTER TABLE "public"."hacienda_declaraciones" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_inmuebles" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "contribuyente_id" "text" NOT NULL,
    "numero_catastro" "text" NOT NULL,
    "direccion" "text" NOT NULL,
    "uso" "text" DEFAULT 'comercial'::"text",
    "valor_fiscal_bs" numeric(18,2) DEFAULT 0.00,
    "estado" "text" DEFAULT 'activo'::"text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_inmuebles" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_metodos_pago" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "cuenta_id" "text",
    "tipo" "text" DEFAULT 'transferencia'::"text" NOT NULL,
    "nombre" "text" NOT NULL,
    "banco" "text",
    "telefono" "text",
    "identificacion" "text",
    "titular" "text",
    "instrucciones" "text",
    "activo" boolean DEFAULT true,
    "orden" integer DEFAULT 0,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_metodos_pago" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_pagos" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "numero_recibo" "text",
    "contribuyente_id" "text" NOT NULL,
    "declaracion_id" "text",
    "banco_origen" "text",
    "banco_destino" "text" NOT NULL,
    "referencia_bancaria" "text" NOT NULL,
    "fecha_pago" "date" NOT NULL,
    "monto_bs" numeric(18,2) DEFAULT 0.00 NOT NULL,
    "comprobante_url" "text",
    "metodo" "text" DEFAULT 'transferencia'::"text" NOT NULL,
    "estado" "text" DEFAULT 'pendiente'::"text" NOT NULL,
    "verificado_por" "text",
    "fecha_verificacion" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "cuenta_id" "text",
    "metodo_pago_id" "text",
    "motivo_rechazo" "text",
    "tipo_pago" "text" DEFAULT 'total'::"text"
);


ALTER TABLE "public"."hacienda_pagos" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_patentes" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "numero_patente" "text" NOT NULL,
    "contribuyente_id" "text" NOT NULL,
    "tipo" "text" DEFAULT 'comercial'::"text" NOT NULL,
    "codigo_locat" "text",
    "descripcion_actividad" "text",
    "alicuota" numeric(6,4) DEFAULT 0.0150,
    "minimo_tributable_tcmmv" numeric(10,2) DEFAULT 0.50,
    "datos_especificos" "jsonb" DEFAULT '{}'::"jsonb",
    "estado" "text" DEFAULT 'activa'::"text" NOT NULL,
    "fecha_emision" "date" DEFAULT CURRENT_DATE,
    "fecha_vencimiento" "date",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_patentes" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_popups" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "titulo" "text" NOT NULL,
    "mensaje" "text",
    "tipo" "text" DEFAULT 'mixto'::"text",
    "imagen_url" "text",
    "enlace_url" "text",
    "destino" "text" DEFAULT 'portal'::"text",
    "activo" boolean DEFAULT true,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_popups" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_publicidad" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "contribuyente_id" "text" NOT NULL,
    "tipo" "text" NOT NULL,
    "ubicacion" "text" NOT NULL,
    "metros_cuadrados" numeric(10,2) DEFAULT 0.00,
    "texto_aviso" "text",
    "estado" "text" DEFAULT 'activo'::"text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_publicidad" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_ramos_ingreso" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "codigo" "text" NOT NULL,
    "nombre" "text" NOT NULL,
    "descripcion" "text",
    "activo" boolean DEFAULT true,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_ramos_ingreso" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_solvencias" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "numero_solvencia" "text" NOT NULL,
    "contribuyente_id" "text" NOT NULL,
    "tipo" "text" DEFAULT 'unica'::"text" NOT NULL,
    "codigo_qr" "text" NOT NULL,
    "fecha_emision" "date" DEFAULT CURRENT_DATE,
    "fecha_vencimiento" "date" NOT NULL,
    "emitido_por" "text",
    "estado" "text" DEFAULT 'valida'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_solvencias" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_tarifas_ordenanza" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "ramo" "text" DEFAULT 'vehiculos'::"text" NOT NULL,
    "codigo" "text" NOT NULL,
    "nombre" "text" NOT NULL,
    "unidad_calculo" "text" DEFAULT 'tcmmv_fijo'::"text" NOT NULL,
    "valor" numeric(12,4) DEFAULT 0.0000 NOT NULL,
    "periodicidad" "text" DEFAULT 'anual'::"text" NOT NULL,
    "descripcion" "text",
    "activo" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_tarifas_ordenanza" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_tramites" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "numero_tramite" "text" NOT NULL,
    "contribuyente_id" "text" NOT NULL,
    "departamento" "text" DEFAULT 'hacienda'::"text" NOT NULL,
    "nombre_tramite" "text" NOT NULL,
    "motivo" "text",
    "tasa_bs" numeric(18,2) DEFAULT 0.00,
    "pago_id" "text",
    "estado" "text" DEFAULT 'iniciado'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."hacienda_tramites" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hacienda_vehiculos" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "contribuyente_id" "text" NOT NULL,
    "placa" "text" NOT NULL,
    "marca" "text",
    "modelo" "text",
    "anio" integer,
    "uso" "text" DEFAULT 'carga'::"text",
    "estado" "text" DEFAULT 'activo'::"text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "tipo" "text" DEFAULT 'automovil'::"text",
    "color" "text",
    "serial_carroceria" "text",
    "serial_motor" "text",
    "capacidad_puestos" integer DEFAULT 5,
    "capacidad_carga" numeric(10,2) DEFAULT 0,
    "numero_ejes" integer DEFAULT 2,
    "numero_titulo" "text",
    "fotos" "jsonb" DEFAULT '[]'::"jsonb"
);


ALTER TABLE "public"."hacienda_vehiculos" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."user_profiles" (
    "user_id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "email" "text" NOT NULL,
    "nombre" "text" NOT NULL,
    "cargo" "text",
    "rol" "text" DEFAULT 'recaudador'::"text",
    "permisos" "jsonb" DEFAULT '{}'::"jsonb",
    "activo" boolean DEFAULT true,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."user_profiles" OWNER TO "postgres";


ALTER TABLE ONLY "public"."hacienda_actividades_locat"
    ADD CONSTRAINT "hacienda_actividades_locat_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_carrusel"
    ADD CONSTRAINT "hacienda_carrusel_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_conciliacion_desglose"
    ADD CONSTRAINT "hacienda_conciliacion_desglose_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_conciliacion"
    ADD CONSTRAINT "hacienda_conciliacion_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_contribuyentes"
    ADD CONSTRAINT "hacienda_contribuyentes_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_contribuyentes"
    ADD CONSTRAINT "hacienda_contribuyentes_rif_key" UNIQUE ("rif");



ALTER TABLE ONLY "public"."hacienda_cuentas"
    ADD CONSTRAINT "hacienda_cuentas_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_declaraciones"
    ADD CONSTRAINT "hacienda_declaracion_unica" UNIQUE ("contribuyente_id", "patente_id", "anio", "mes");



ALTER TABLE ONLY "public"."hacienda_declaraciones"
    ADD CONSTRAINT "hacienda_declaraciones_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_inmuebles"
    ADD CONSTRAINT "hacienda_inmuebles_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_metodos_pago"
    ADD CONSTRAINT "hacienda_metodos_pago_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_pagos"
    ADD CONSTRAINT "hacienda_pagos_numero_recibo_key" UNIQUE ("numero_recibo");



ALTER TABLE ONLY "public"."hacienda_pagos"
    ADD CONSTRAINT "hacienda_pagos_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_patentes"
    ADD CONSTRAINT "hacienda_patentes_numero_patente_key" UNIQUE ("numero_patente");



ALTER TABLE ONLY "public"."hacienda_patentes"
    ADD CONSTRAINT "hacienda_patentes_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_popups"
    ADD CONSTRAINT "hacienda_popups_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_publicidad"
    ADD CONSTRAINT "hacienda_publicidad_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_ramos_ingreso"
    ADD CONSTRAINT "hacienda_ramos_ingreso_codigo_key" UNIQUE ("codigo");



ALTER TABLE ONLY "public"."hacienda_ramos_ingreso"
    ADD CONSTRAINT "hacienda_ramos_ingreso_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_solvencias"
    ADD CONSTRAINT "hacienda_solvencias_numero_solvencia_key" UNIQUE ("numero_solvencia");



ALTER TABLE ONLY "public"."hacienda_solvencias"
    ADD CONSTRAINT "hacienda_solvencias_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_tarifas_ordenanza"
    ADD CONSTRAINT "hacienda_tarifas_ordenanza_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_tramites"
    ADD CONSTRAINT "hacienda_tramites_numero_tramite_key" UNIQUE ("numero_tramite");



ALTER TABLE ONLY "public"."hacienda_tramites"
    ADD CONSTRAINT "hacienda_tramites_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hacienda_vehiculos"
    ADD CONSTRAINT "hacienda_vehiculos_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."user_profiles"
    ADD CONSTRAINT "user_profiles_email_key" UNIQUE ("email");



ALTER TABLE ONLY "public"."user_profiles"
    ADD CONSTRAINT "user_profiles_pkey" PRIMARY KEY ("user_id");



ALTER TABLE ONLY "public"."hacienda_conciliacion"
    ADD CONSTRAINT "hacienda_conciliacion_cuenta_id_fkey" FOREIGN KEY ("cuenta_id") REFERENCES "public"."hacienda_cuentas"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."hacienda_conciliacion_desglose"
    ADD CONSTRAINT "hacienda_conciliacion_desglose_conciliacion_id_fkey" FOREIGN KEY ("conciliacion_id") REFERENCES "public"."hacienda_conciliacion"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."hacienda_conciliacion_desglose"
    ADD CONSTRAINT "hacienda_conciliacion_desglose_cuenta_id_fkey" FOREIGN KEY ("cuenta_id") REFERENCES "public"."hacienda_cuentas"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."hacienda_conciliacion_desglose"
    ADD CONSTRAINT "hacienda_conciliacion_desglose_pago_id_fkey" FOREIGN KEY ("pago_id") REFERENCES "public"."hacienda_pagos"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."hacienda_declaraciones"
    ADD CONSTRAINT "hacienda_declaraciones_contribuyente_id_fkey" FOREIGN KEY ("contribuyente_id") REFERENCES "public"."hacienda_contribuyentes"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."hacienda_declaraciones"
    ADD CONSTRAINT "hacienda_declaraciones_patente_id_fkey" FOREIGN KEY ("patente_id") REFERENCES "public"."hacienda_patentes"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."hacienda_inmuebles"
    ADD CONSTRAINT "hacienda_inmuebles_contribuyente_id_fkey" FOREIGN KEY ("contribuyente_id") REFERENCES "public"."hacienda_contribuyentes"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."hacienda_metodos_pago"
    ADD CONSTRAINT "hacienda_metodos_pago_cuenta_id_fkey" FOREIGN KEY ("cuenta_id") REFERENCES "public"."hacienda_cuentas"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."hacienda_pagos"
    ADD CONSTRAINT "hacienda_pagos_contribuyente_id_fkey" FOREIGN KEY ("contribuyente_id") REFERENCES "public"."hacienda_contribuyentes"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."hacienda_pagos"
    ADD CONSTRAINT "hacienda_pagos_cuenta_id_fkey" FOREIGN KEY ("cuenta_id") REFERENCES "public"."hacienda_cuentas"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."hacienda_pagos"
    ADD CONSTRAINT "hacienda_pagos_declaracion_id_fkey" FOREIGN KEY ("declaracion_id") REFERENCES "public"."hacienda_declaraciones"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."hacienda_pagos"
    ADD CONSTRAINT "hacienda_pagos_metodo_pago_id_fkey" FOREIGN KEY ("metodo_pago_id") REFERENCES "public"."hacienda_metodos_pago"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."hacienda_patentes"
    ADD CONSTRAINT "hacienda_patentes_contribuyente_id_fkey" FOREIGN KEY ("contribuyente_id") REFERENCES "public"."hacienda_contribuyentes"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."hacienda_publicidad"
    ADD CONSTRAINT "hacienda_publicidad_contribuyente_id_fkey" FOREIGN KEY ("contribuyente_id") REFERENCES "public"."hacienda_contribuyentes"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."hacienda_solvencias"
    ADD CONSTRAINT "hacienda_solvencias_contribuyente_id_fkey" FOREIGN KEY ("contribuyente_id") REFERENCES "public"."hacienda_contribuyentes"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."hacienda_tramites"
    ADD CONSTRAINT "hacienda_tramites_contribuyente_id_fkey" FOREIGN KEY ("contribuyente_id") REFERENCES "public"."hacienda_contribuyentes"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."hacienda_tramites"
    ADD CONSTRAINT "hacienda_tramites_pago_id_fkey" FOREIGN KEY ("pago_id") REFERENCES "public"."hacienda_pagos"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."hacienda_vehiculos"
    ADD CONSTRAINT "hacienda_vehiculos_contribuyente_id_fkey" FOREIGN KEY ("contribuyente_id") REFERENCES "public"."hacienda_contribuyentes"("id") ON DELETE CASCADE;



CREATE POLICY "Permisivo hacienda_actividades_locat" ON "public"."hacienda_actividades_locat" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_conciliacion" ON "public"."hacienda_conciliacion" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_conciliacion_desglose" ON "public"."hacienda_conciliacion_desglose" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_contribuyentes" ON "public"."hacienda_contribuyentes" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_cuentas" ON "public"."hacienda_cuentas" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_declaraciones" ON "public"."hacienda_declaraciones" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_inmuebles" ON "public"."hacienda_inmuebles" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_metodos_pago" ON "public"."hacienda_metodos_pago" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_pagos" ON "public"."hacienda_pagos" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_patentes" ON "public"."hacienda_patentes" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_publicidad" ON "public"."hacienda_publicidad" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_ramos_ingreso" ON "public"."hacienda_ramos_ingreso" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_solvencias" ON "public"."hacienda_solvencias" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_tarifas_ordenanza" ON "public"."hacienda_tarifas_ordenanza" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_tramites" ON "public"."hacienda_tramites" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo hacienda_vehiculos" ON "public"."hacienda_vehiculos" USING (true) WITH CHECK (true);



CREATE POLICY "Permisivo user_profiles" ON "public"."user_profiles" USING (true) WITH CHECK (true);



CREATE POLICY "Permitir_todo_hacienda_carrusel" ON "public"."hacienda_carrusel" USING (true) WITH CHECK (true);



CREATE POLICY "Permitir_todo_hacienda_popups" ON "public"."hacienda_popups" USING (true) WITH CHECK (true);



ALTER TABLE "public"."hacienda_actividades_locat" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_carrusel" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_conciliacion" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_conciliacion_desglose" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_contribuyentes" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_cuentas" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_declaraciones" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_inmuebles" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_metodos_pago" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_pagos" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_patentes" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_popups" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_publicidad" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_ramos_ingreso" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_solvencias" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_tarifas_ordenanza" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_tramites" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hacienda_vehiculos" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."user_profiles" ENABLE ROW LEVEL SECURITY;




ALTER PUBLICATION "supabase_realtime" OWNER TO "postgres";






ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_actividades_locat";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_conciliacion";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_conciliacion_desglose";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_contribuyentes";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_cuentas";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_declaraciones";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_inmuebles";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_metodos_pago";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_pagos";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_patentes";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_popups";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_publicidad";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_ramos_ingreso";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_solvencias";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_tarifas_ordenanza";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_tramites";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hacienda_vehiculos";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."user_profiles";



GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";






















































































































































GRANT ALL ON FUNCTION "public"."rls_auto_enable"() TO "anon";
GRANT ALL ON FUNCTION "public"."rls_auto_enable"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rls_auto_enable"() TO "service_role";


















GRANT ALL ON TABLE "public"."hacienda_actividades_locat" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_actividades_locat" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_actividades_locat" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_carrusel" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_carrusel" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_carrusel" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_conciliacion" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_conciliacion" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_conciliacion" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_conciliacion_desglose" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_conciliacion_desglose" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_conciliacion_desglose" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_contribuyentes" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_contribuyentes" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_contribuyentes" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_cuentas" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_cuentas" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_cuentas" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_declaraciones" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_declaraciones" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_declaraciones" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_inmuebles" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_inmuebles" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_inmuebles" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_metodos_pago" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_metodos_pago" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_metodos_pago" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_pagos" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_pagos" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_pagos" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_patentes" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_patentes" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_patentes" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_popups" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_popups" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_popups" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_publicidad" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_publicidad" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_publicidad" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_ramos_ingreso" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_ramos_ingreso" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_ramos_ingreso" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_solvencias" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_solvencias" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_solvencias" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_tarifas_ordenanza" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_tarifas_ordenanza" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_tarifas_ordenanza" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_tramites" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_tramites" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_tramites" TO "service_role";



GRANT ALL ON TABLE "public"."hacienda_vehiculos" TO "anon";
GRANT ALL ON TABLE "public"."hacienda_vehiculos" TO "authenticated";
GRANT ALL ON TABLE "public"."hacienda_vehiculos" TO "service_role";



GRANT ALL ON TABLE "public"."user_profiles" TO "anon";
GRANT ALL ON TABLE "public"."user_profiles" TO "authenticated";
GRANT ALL ON TABLE "public"."user_profiles" TO "service_role";









ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "service_role";



































