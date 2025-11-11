-- View: quick high-risk dashboard
CREATE OR REPLACE VIEW v_recent_high_risk AS
SELECT
  r.created_at,
  t.txn_id,
  u.full_name,
  t.amount, t.currency,
  r.risk_tier, r.recommended_action, r.confidence,
  r.explanation_short
FROM risk_events r
JOIN transactions t ON t.txn_id = r.txn_id
LEFT JOIN users u ON u.user_id = t.user_id
WHERE r.risk_tier = 'High'
ORDER BY r.created_at DESC;

-- Function: simple rules + mapping score -> tier & action
CREATE OR REPLACE FUNCTION evaluate_risk_and_recommend(
  p_txn_id UUID,
  p_score NUMERIC
) RETURNS risk_events AS $$
DECLARE
  v_rec risk_events;
  v_t transactions;
  v_ac accounts;
  v_risk TEXT;
  v_action TEXT;
  v_conf INT;
  v_exp TEXT;
  v_expl JSONB;
  v_log TEXT;
  v_mult NUMERIC;
BEGIN
  SELECT * INTO v_t FROM transactions WHERE txn_id = p_txn_id;
  SELECT * INTO v_ac FROM accounts WHERE account_id = v_t.account_id;

  v_mult := CASE WHEN v_ac.avg_txn_amount = 0 THEN 999
                 ELSE (v_t.amount / v_ac.avg_txn_amount) END;

  -- derive tier
  IF p_score >= 0.85 OR v_mult > 15 OR v_ac.previous_chargebacks >= 2 THEN
     v_risk := 'High';
     v_action := 'hold_for_review';
     v_conf := LEAST(100, ROUND(p_score*100)+5);
  ELSIF p_score >= 0.6 OR v_mult > 5 THEN
     v_risk := 'Medium';
     v_action := 'challenge_2fa';
     v_conf := ROUND(p_score*100);
  ELSE
     v_risk := 'Low';
     v_action := 'allow';
     v_conf := ROUND(GREATEST(0.5, 1 - p_score) * 100);
  END IF;

  v_exp := 'Risk due to model score and amount vs user average.';
  v_expl := jsonb_build_array(
      jsonb_build_object('feature','ml_score','value',p_score,'impact',p_score),
      jsonb_build_object('feature','amount_vs_avg','value',v_mult,'impact',CASE WHEN v_mult>5 THEN 0.25 ELSE 0.05 END),
      jsonb_build_object('feature','previous_chargebacks','value',v_ac.previous_chargebacks,'impact',CASE WHEN v_ac.previous_chargebacks>0 THEN 0.15 ELSE 0.0 END)
  );

  v_log := 'INC-' || to_char(now(),'YYYYMMDD') || '-' || lpad((random()*999999)::int::text,6,'0');

  INSERT INTO risk_events (txn_id, risk_tier, recommended_action, explanation_short,
                           explanation_technical, confidence, escalation_required, log_ref)
  VALUES (p_txn_id, v_risk, v_action, v_exp, v_expl, v_conf, (v_risk='High'), v_log)
  ON CONFLICT (txn_id) DO UPDATE
    SET risk_tier = EXCLUDED.risk_tier,
        recommended_action = EXCLUDED.recommended_action,
        explanation_short = EXCLUDED.explanation_short,
        explanation_technical = EXCLUDED.explanation_technical,
        confidence = EXCLUDED.confidence,
        escalation_required = EXCLUDED.escalation_required,
        log_ref = EXCLUDED.log_ref
  RETURNING * INTO v_rec;

  INSERT INTO audit_log(object_type, object_id, action, details)
  VALUES ('transaction', p_txn_id, 'evaluate_risk', jsonb_build_object('score',p_score));

  RETURN v_rec;
END;
$$ LANGUAGE plpgsql;

-- Convenience query examples:
-- 1) Last 5 txns for a user (by email)
-- SELECT t.* FROM transactions t
-- JOIN users u USING(user_id)
-- WHERE u.email='akash@example.com'
-- ORDER BY t.created_at DESC LIMIT 5;
