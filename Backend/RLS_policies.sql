
DO $$
DECLARE
    tbl TEXT;
    tables TEXT[] := ARRAY[
        'personal_info',
        'locations',
        'skills',
        'experience',
        'education',
        'projects',
        'certifications',
        'technical_participation',
        'co_curricular',
        'extra_curricular',
        'achievements'
    ];
BEGIN
    FOREACH tbl IN ARRAY tables LOOP

        -- Ensure RLS is enabled
        EXECUTE format(
            'ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY',
            tbl
        );

        -- Remove previous policy with this name
        EXECUTE format(
            'DROP POLICY IF EXISTS "user_owns_records" ON public.%I',
            tbl
        );

        -- Create CRUD policy
        EXECUTE format(
            'CREATE POLICY "user_owns_records"
            ON public.%I
            FOR ALL
            TO authenticated
            USING (auth.uid() = user_id)
            WITH CHECK (auth.uid() = user_id)',
            tbl
        );

        -- Grant table permissions
        EXECUTE format(
            'GRANT SELECT, INSERT, UPDATE, DELETE
            ON public.%I TO authenticated',
            tbl
        );

    END LOOP;
END $$;
