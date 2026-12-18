CREATE TABLE IF NOT EXISTS openchpl.rwt_results_change_request_report (
  id bigserial NOT NULL,
  report_date date NOT NULL,
  certification_body_id bigint NULL,
  applicable_listing_count bigint NULL,
  approved_count bigint NULL,
  pending_acb_action_count bigint NULL,
  pending_developer_action_count bigint NULL,
  no_submission_in_window_count bigint NULL,
  reporting_window_start date,
  reporting_window_end date,
  creation_date timestamp without time zone NOT NULL DEFAULT now(),
  last_modified_date timestamp without time zone NOT NULL DEFAULT now(),
  last_modified_user bigint NULL,
  last_modified_sso_user uuid NULL,
  deleted boolean NOT NULL DEFAULT false,
  CONSTRAINT rwt_results_change_request_report_pk PRIMARY KEY (id),
  CONSTRAINT certification_body_fk FOREIGN KEY (certification_body_id) 
    REFERENCES openchpl.certification_body (certification_body_id)
    ON DELETE CASCADE
);

CREATE OR replace TRIGGER rwt_results_change_request_report_audit AFTER INSERT OR UPDATE OR DELETE on openchpl.rwt_results_change_request_report FOR EACH ROW EXECUTE PROCEDURE audit.if_modified_func();
CREATE OR replace TRIGGER rwt_results_change_request_report_timestamp BEFORE UPDATE on openchpl.rwt_results_change_request_report FOR EACH ROW EXECUTE PROCEDURE openchpl.update_last_modified_date_column();
DROP TRIGGER IF EXISTS rwt_results_change_request_report_last_modified_user_constraint ON openchpl.rwt_results_change_request_report;
CREATE CONSTRAINT TRIGGER rwt_results_change_request_report_last_modified_user_constraint AFTER INSERT OR UPDATE ON openchpl.rwt_results_change_request_report DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE PROCEDURE openchpl.last_modified_user_constraint();

CREATE TABLE IF NOT EXISTS openchpl.rwt_results_change_request_report_listing (
  id bigserial NOT NULL,
  rwt_results_change_request_report_id bigint NOT NULL,
  listing_id bigint NULL,
  change_request_status_id bigint NULL,
  creation_date timestamp without time zone NOT NULL DEFAULT now(),
  last_modified_date timestamp without time zone NOT NULL DEFAULT now(),
  last_modified_user bigint NULL,
  last_modified_sso_user uuid NULL,
  deleted boolean NOT NULL DEFAULT false,
  CONSTRAINT rwt_results_change_request_report_listing_pk PRIMARY KEY (id),
  CONSTRAINT rwt_results_change_request_report_fk FOREIGN KEY (rwt_results_change_request_report_id) 
    REFERENCES openchpl.rwt_results_change_request_report (id)
    ON DELETE CASCADE,
  CONSTRAINT listing_fk FOREIGN KEY (listing_id) 
    REFERENCES openchpl.certified_product (certified_product_id)
    ON DELETE CASCADE,
  CONSTRAINT change_request_status_fk FOREIGN KEY (change_request_status_id) 
    REFERENCES openchpl.change_request_status (id)
    ON DELETE CASCADE
);

CREATE OR replace TRIGGER rwt_results_change_request_report_listing_audit AFTER INSERT OR UPDATE OR DELETE on openchpl.rwt_results_change_request_report_listing FOR EACH ROW EXECUTE PROCEDURE audit.if_modified_func();
CREATE OR replace TRIGGER rwt_results_change_request_report_listing_timestamp BEFORE UPDATE on openchpl.rwt_results_change_request_report_listing FOR EACH ROW EXECUTE PROCEDURE openchpl.update_last_modified_date_column();
DROP TRIGGER IF EXISTS rwt_results_change_request_report_listing_last_modified_user_constraint ON openchpl.rwt_results_change_request_report_listing;
CREATE CONSTRAINT TRIGGER rwt_results_change_request_report_listing_last_modified_user_constraint AFTER INSERT OR UPDATE ON openchpl.rwt_results_change_request_report_listing DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE PROCEDURE openchpl.last_modified_user_constraint();

CREATE TABLE IF NOT EXISTS openchpl.sbul_change_request_report (
  id bigserial NOT NULL,
  report_date date NOT NULL,
  certification_body_id bigint NULL,
  applicable_listing_count bigint NULL,
  approved_count bigint NULL,
  pending_acb_action_count bigint NULL,
  pending_developer_action_count bigint NULL,
  no_submission_in_window_count bigint NULL,
  reporting_window_start date,
  reporting_window_end date,
  creation_date timestamp without time zone NOT NULL DEFAULT now(),
  last_modified_date timestamp without time zone NOT NULL DEFAULT now(),
  last_modified_user bigint NULL,
  last_modified_sso_user uuid NULL,
  deleted boolean NOT NULL DEFAULT false,
  CONSTRAINT sbul_change_request_report_pk PRIMARY KEY (id),
  CONSTRAINT certification_body_fk FOREIGN KEY (certification_body_id) 
    REFERENCES openchpl.certification_body (certification_body_id)
    ON DELETE CASCADE
);

CREATE OR replace TRIGGER sbul_change_request_report_audit AFTER INSERT OR UPDATE OR DELETE on openchpl.sbul_change_request_report FOR EACH ROW EXECUTE PROCEDURE audit.if_modified_func();
CREATE OR replace TRIGGER sbul_change_request_report_timestamp BEFORE UPDATE on openchpl.sbul_change_request_report FOR EACH ROW EXECUTE PROCEDURE openchpl.update_last_modified_date_column();
DROP TRIGGER IF EXISTS sbul_change_request_report_last_modified_user_constraint ON openchpl.sbul_change_request_report;
CREATE CONSTRAINT TRIGGER sbul_change_request_report_last_modified_user_constraint AFTER INSERT OR UPDATE ON openchpl.sbul_change_request_report DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE PROCEDURE openchpl.last_modified_user_constraint();

CREATE TABLE IF NOT EXISTS openchpl.sbul_change_request_report_listing (
  id bigserial NOT NULL,
  sbul_change_request_report_id bigint NOT NULL,
  listing_id bigint NULL,
  change_request_status_id bigint NULL,
  creation_date timestamp without time zone NOT NULL DEFAULT now(),
  last_modified_date timestamp without time zone NOT NULL DEFAULT now(),
  last_modified_user bigint NULL,
  last_modified_sso_user uuid NULL,
  deleted boolean NOT NULL DEFAULT false,
  CONSTRAINT sbul_change_request_report_listing_pk PRIMARY KEY (id),
  CONSTRAINT sbul_change_request_report_fk FOREIGN KEY (sbul_change_request_report_id) 
    REFERENCES openchpl.sbul_change_request_report (id)
    ON DELETE CASCADE,
  CONSTRAINT listing_fk FOREIGN KEY (listing_id) 
    REFERENCES openchpl.certified_product (certified_product_id)
    ON DELETE CASCADE,
  CONSTRAINT change_request_status_fk FOREIGN KEY (change_request_status_id) 
    REFERENCES openchpl.change_request_status (id)
    ON DELETE CASCADE
);

CREATE OR replace TRIGGER sbul_change_request_report_listing_audit AFTER INSERT OR UPDATE OR DELETE on openchpl.sbul_change_request_report_listing FOR EACH ROW EXECUTE PROCEDURE audit.if_modified_func();
CREATE OR replace TRIGGER sbul_change_request_report_listing_timestamp BEFORE UPDATE on openchpl.sbul_change_request_report_listing FOR EACH ROW EXECUTE PROCEDURE openchpl.update_last_modified_date_column();
DROP TRIGGER IF EXISTS sbul_change_request_report_listing_last_modified_user_constraint ON openchpl.sbul_change_request_report_listing;
CREATE CONSTRAINT TRIGGER sbul_change_request_report_listing_last_modified_user_constraint AFTER INSERT OR UPDATE ON openchpl.sbul_change_request_report_listing DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE PROCEDURE openchpl.last_modified_user_constraint();
