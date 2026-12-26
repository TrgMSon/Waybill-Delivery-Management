ALTER TABLE cod_settlements
    DROP CONSTRAINT chk_cod_status;

UPDATE cod_settlements
SET status = CASE
    WHEN expected_amount = submitted_amount THEN 'MATCHED'
    ELSE 'DISCREPANCY'
END
WHERE status = 'OPEN';

ALTER TABLE cod_settlements
    ALTER COLUMN status SET DEFAULT 'DISCREPANCY';

ALTER TABLE cod_settlements
    ADD CONSTRAINT chk_cod_status CHECK (status IN ('MATCHED', 'DISCREPANCY'));
