-- Deployment file for version 28.10.2
--     as of 2026-12-22
-- ./changes/ocd-5617.sql
-- OCD-5617: Remove the (g)(3) Standard
--
-- The "NISTIR 7742 ..." standard (citation 170.315(g)(3)(iv)) was added to 170.315 (g)(3) by mistake and
-- is considered bad data. Hard delete it and every reference to it.
--
-- Rows are deleted child-to-parent because the foreign keys to openchpl.standard are not ON DELETE CASCADE.
-- Soft-deleted certification_result_standard rows are deleted too, since they still hold the foreign key.
--
-- Repeatable: the standard is found by value and citation, so once it has been deleted
-- this does nothing.
--
-- The audit triggers will write the deleted rows to audit.logged_actions; those rows are left in place.
DO $$
DECLARE
    v_standard_ids bigint[];
    v_count bigint;
BEGIN
    SELECT array_agg(s.id)
    INTO v_standard_ids
    FROM openchpl.standard s
    WHERE s.regulatory_text_citation = '170.315(g)(3)(iv)'
        AND s.value LIKE 'NISTIR 7742 Customized Common Industry Format Template%';

    IF v_standard_ids IS NULL THEN
        RAISE NOTICE 'OCD-5617: the (g)(3) standard does not exist; nothing to delete.';
        RETURN;
    END IF;

    DELETE FROM openchpl.certification_result_standard
    WHERE standard_id = ANY(v_standard_ids);
    GET DIAGNOSTICS v_count = ROW_COUNT;
    RAISE NOTICE 'OCD-5617: deleted % certification_result_standard row(s)', v_count;

    DELETE FROM openchpl.updated_criterion_status_report
    WHERE standard_id = ANY(v_standard_ids);
    GET DIAGNOSTICS v_count = ROW_COUNT;
    RAISE NOTICE 'OCD-5617: deleted % updated_criterion_status_report row(s)', v_count;

    DELETE FROM openchpl.standard_criteria_map
    WHERE standard_id = ANY(v_standard_ids);
    GET DIAGNOSTICS v_count = ROW_COUNT;
    RAISE NOTICE 'OCD-5617: deleted % standard_criteria_map row(s)', v_count;

    DELETE FROM openchpl.standard
    WHERE id = ANY(v_standard_ids);
    GET DIAGNOSTICS v_count = ROW_COUNT;
    RAISE NOTICE 'OCD-5617: deleted % standard row(s)', v_count;
END $$;
;
insert into openchpl.data_model_version (version, deploy_date, last_modified_user) values ('28.10.2', '2026-12-22', -1);
\i dev/openchpl_soft-delete.sql
\i dev/openchpl_views.sql
\i dev/openchpl_grant-all.sql
