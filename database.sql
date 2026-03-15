-- =============================================
-- EXTENSÕES NECESSÁRIAS
-- =============================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "pg_trgm"; -- busca textual

-- =============================================
-- ENUMS
-- =============================================
CREATE TYPE user_role AS ENUM ('admin', 'partner', 'client');
CREATE TYPE product_status AS ENUM (
  'lead',
  'em_analise',
  'documentacao',
  'aprovado',
  'em_processamento',
  'concluido',
  'cancelado',
  'reprovado'
);
CREATE TYPE acquisition_source AS ENUM (
  'qrcode',
  'link_parceiro',
  'indicacao_parceiro',
  'indicacao_cliente',
  'link_direto',
  'campanha',
  'organico'
);
CREATE TYPE commission_status AS ENUM (
  'pendente',
  'liberado',
  'pago',
  'cancelado'
);
CREATE TYPE kanban_column AS ENUM (
  'novo',
  'contato',
  'proposta',
  'negociacao',
  'fechado_ganho',
  'fechado_perdido'
);

-- =============================================
-- TABELA: profiles (extensão do auth.users)
-- =============================================
CREATE TABLE profiles (
  id            UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role          user_role NOT NULL DEFAULT 'partner',
  full_name     TEXT NOT NULL,
  email         TEXT NOT NULL UNIQUE,
  phone         TEXT,
  avatar_url    TEXT,
  cpf_cnpj      TEXT UNIQUE,
  address       JSONB DEFAULT '{}',
  is_active     BOOLEAN DEFAULT TRUE,
  referral_code TEXT UNIQUE DEFAULT encode(gen_random_bytes(6), 'hex'),
  referred_by   UUID REFERENCES profiles(id),
  metadata      JSONB DEFAULT '{}',
  created_at    TIMESTAMPTZ DEFAULT NOW(),
  updated_at    TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- TABELA: partners (dados extras de parceiros)
-- =============================================
CREATE TABLE partners (
  id               UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  profile_id       UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  commission_rate  DECIMAL(5,2) DEFAULT 5.00, -- % padrão
  tier             TEXT DEFAULT 'bronze', -- bronze, silver, gold, platinum
  bank_info        JSONB DEFAULT '{}', -- dados bancários criptografados
  qr_code_url      TEXT, -- QR code gerado para o parceiro
  total_clients    INTEGER DEFAULT 0,
  total_revenue    DECIMAL(15,2) DEFAULT 0.00,
  total_commission DECIMAL(15,2) DEFAULT 0.00,
  is_verified      BOOLEAN DEFAULT FALSE,
  notes            TEXT,
  created_at       TIMESTAMPTZ DEFAULT NOW(),
  updated_at       TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(profile_id)
);

-- =============================================
-- TABELA: clients
-- =============================================
CREATE TABLE clients (
  id               UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  profile_id       UUID REFERENCES profiles(id), -- se o cliente tiver login
  partner_id       UUID NOT NULL REFERENCES partners(id),
  full_name        TEXT NOT NULL,
  email            TEXT NOT NULL,
  phone            TEXT,
  cpf_cnpj         TEXT,
  acquisition_src  acquisition_source NOT NULL DEFAULT 'link_parceiro',
  referral_code    TEXT, -- código do parceiro que indicou
  utm_source       TEXT,
  utm_campaign     TEXT,
  ip_address       INET,
  kanban_column    kanban_column DEFAULT 'novo',
  kanban_position  INTEGER DEFAULT 0,
  notes            TEXT,
  metadata         JSONB DEFAULT '{}',
  is_active        BOOLEAN DEFAULT TRUE,
  created_at       TIMESTAMPTZ DEFAULT NOW(),
  updated_at       TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- TABELA: products (catálogo de produtos/serviços)
-- =============================================
CREATE TABLE products (
  id               UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name             TEXT NOT NULL,
  description      TEXT,
  category         TEXT NOT NULL,
  base_price       DECIMAL(15,2),
  commission_rate  DECIMAL(5,2) DEFAULT 5.00,
  flow_steps       JSONB DEFAULT '[]', -- etapas do fluxo deste produto
  qr_code_url      TEXT, -- QR code global do produto
  is_active        BOOLEAN DEFAULT TRUE,
  icon             TEXT, -- emoji ou URL de ícone
  color            TEXT DEFAULT '#6366f1',
  created_at       TIMESTAMPTZ DEFAULT NOW(),
  updated_at       TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- TABELA: partner_products (QR codes por parceiro+produto)
-- =============================================
CREATE TABLE partner_products (
  id             UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  partner_id     UUID NOT NULL REFERENCES partners(id) ON DELETE CASCADE,
  product_id     UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  qr_code_url    TEXT, -- QR code exclusivo parceiro+produto
  custom_link    TEXT UNIQUE, -- link personalizado
  is_active      BOOLEAN DEFAULT TRUE,
  created_at     TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(partner_id, product_id)
);

-- =============================================
-- TABELA: deals (negociações/oportunidades)
-- =============================================
CREATE TABLE deals (
  id               UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  client_id        UUID NOT NULL REFERENCES clients(id),
  partner_id       UUID NOT NULL REFERENCES partners(id),
  product_id       UUID NOT NULL REFERENCES products(id),
  title            TEXT NOT NULL,
  value            DECIMAL(15,2),
  status           product_status DEFAULT 'lead',
  kanban_column    kanban_column DEFAULT 'novo',
  kanban_position  INTEGER DEFAULT 0,
  expected_close   DATE,
  closed_at        TIMESTAMPTZ,
  notes            TEXT,
  metadata         JSONB DEFAULT '{}',
  created_at       TIMESTAMPTZ DEFAULT NOW(),
  updated_at       TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- TABELA: deal_flow_history (histórico de andamento)
-- =============================================
CREATE TABLE deal_flow_history (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  deal_id     UUID NOT NULL REFERENCES deals(id) ON DELETE CASCADE,
  from_status product_status,
  to_status   product_status NOT NULL,
  changed_by  UUID REFERENCES profiles(id),
  notes       TEXT,
  attachments JSONB DEFAULT '[]',
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- TABELA: commissions
-- =============================================
CREATE TABLE commissions (
  id             UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  deal_id        UUID NOT NULL REFERENCES deals(id),
  partner_id     UUID NOT NULL REFERENCES partners(id),
  amount         DECIMAL(15,2) NOT NULL,
  rate           DECIMAL(5,2) NOT NULL,
  status         commission_status DEFAULT 'pendente',
  payment_date   DATE,
  payment_proof  TEXT,
  notes          TEXT,
  created_at     TIMESTAMPTZ DEFAULT NOW(),
  updated_at     TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- TABELA: notifications
-- =============================================
CREATE TABLE notifications (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  title       TEXT NOT NULL,
  body        TEXT NOT NULL,
  type        TEXT DEFAULT 'info', -- info, success, warning, error
  is_read     BOOLEAN DEFAULT FALSE,
  action_url  TEXT,
  metadata    JSONB DEFAULT '{}',
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- TABELA: audit_log (log de auditoria)
-- =============================================
CREATE TABLE audit_log (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID REFERENCES profiles(id),
  action      TEXT NOT NULL,
  table_name  TEXT,
  record_id   UUID,
  old_data    JSONB,
  new_data    JSONB,
  ip_address  INET,
  user_agent  TEXT,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- ÍNDICES DE PERFORMANCE
-- =============================================
CREATE INDEX idx_profiles_referral_code ON profiles(referral_code);
CREATE INDEX idx_profiles_referred_by ON profiles(referred_by);
CREATE INDEX idx_clients_partner_id ON clients(partner_id);
CREATE INDEX idx_clients_acquisition_src ON clients(acquisition_src);
CREATE INDEX idx_deals_partner_id ON deals(partner_id);
CREATE INDEX idx_deals_client_id ON deals(client_id);
CREATE INDEX idx_deals_status ON deals(status);
CREATE INDEX idx_deals_kanban ON deals(kanban_column, kanban_position);
CREATE INDEX idx_commissions_partner_id ON commissions(partner_id);
CREATE INDEX idx_commissions_status ON commissions(status);
CREATE INDEX idx_notifications_user_id ON notifications(user_id, is_read);
CREATE INDEX idx_deal_flow_deal_id ON deal_flow_history(deal_id);
CREATE INDEX idx_audit_user_id ON audit_log(user_id, created_at DESC);
CREATE INDEX idx_clients_email_trgm ON clients USING GIN(email gin_trgm_ops);
CREATE INDEX idx_clients_name_trgm ON clients USING GIN(full_name gin_trgm_ops);

-- =============================================
-- HABILITAR RLS EM TODAS AS TABELAS
-- =============================================
ALTER TABLE profiles         ENABLE ROW LEVEL SECURITY;
ALTER TABLE partners         ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients          ENABLE ROW LEVEL SECURITY;
ALTER TABLE products         ENABLE ROW LEVEL SECURITY;
ALTER TABLE partner_products ENABLE ROW LEVEL SECURITY;
ALTER TABLE deals            ENABLE ROW LEVEL SECURITY;
ALTER TABLE deal_flow_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE commissions      ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications    ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_log        ENABLE ROW LEVEL SECURITY;

-- =============================================
-- FUNÇÕES AUXILIARES
-- =============================================
CREATE OR REPLACE FUNCTION get_my_role()
RETURNS user_role LANGUAGE sql STABLE SECURITY DEFINER AS $$
  SELECT role FROM profiles WHERE id = auth.uid();
$$;

CREATE OR REPLACE FUNCTION get_my_partner_id()
RETURNS UUID LANGUAGE sql STABLE SECURITY DEFINER AS $$
  SELECT id FROM partners WHERE profile_id = auth.uid();
$$;

CREATE OR REPLACE FUNCTION is_admin()
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER AS $$
  SELECT EXISTS(SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin');
$$;

-- =============================================
-- POLICIES: profiles
-- =============================================
CREATE POLICY "profiles_select_own" ON profiles
  FOR SELECT USING (id = auth.uid() OR is_admin());

CREATE POLICY "profiles_update_own" ON profiles
  FOR UPDATE USING (id = auth.uid() OR is_admin());

CREATE POLICY "profiles_insert_admin" ON profiles
  FOR INSERT WITH CHECK (is_admin() OR auth.uid() IS NOT NULL);

-- =============================================
-- POLICIES: partners
-- =============================================
CREATE POLICY "partners_select" ON partners
  FOR SELECT USING (
    profile_id = auth.uid() OR
    is_admin() OR
    -- parceiro pode ver seus sub-indicados
    profile_id IN (
      SELECT id FROM profiles WHERE referred_by = auth.uid()
    )
  );

CREATE POLICY "partners_update_own" ON partners
  FOR UPDATE USING (profile_id = auth.uid() OR is_admin());

CREATE POLICY "partners_insert" ON partners
  FOR INSERT WITH CHECK (is_admin() OR profile_id = auth.uid());

-- =============================================
-- POLICIES: clients
-- =============================================
CREATE POLICY "clients_select" ON clients
  FOR SELECT USING (
    partner_id = get_my_partner_id() OR
    is_admin()
  );

CREATE POLICY "clients_insert" ON clients
  FOR INSERT WITH CHECK (
    partner_id = get_my_partner_id() OR is_admin()
  );

CREATE POLICY "clients_update" ON clients
  FOR UPDATE USING (
    partner_id = get_my_partner_id() OR is_admin()
  );

-- =============================================
-- POLICIES: products
-- =============================================
CREATE POLICY "products_select_all" ON products
  FOR SELECT USING (is_active = TRUE OR is_admin());

CREATE POLICY "products_manage_admin" ON products
  FOR ALL USING (is_admin());

-- =============================================
-- POLICIES: deals
-- =============================================
CREATE POLICY "deals_select" ON deals
  FOR SELECT USING (
    partner_id = get_my_partner_id() OR is_admin()
  );

CREATE POLICY "deals_insert" ON deals
  FOR INSERT WITH CHECK (
    partner_id = get_my_partner_id() OR is_admin()
  );

CREATE POLICY "deals_update" ON deals
  FOR UPDATE USING (
    partner_id = get_my_partner_id() OR is_admin()
  );

-- =============================================
-- POLICIES: deal_flow_history
-- =============================================
CREATE POLICY "flow_history_select" ON deal_flow_history
  FOR SELECT USING (
    deal_id IN (
      SELECT id FROM deals WHERE
        partner_id = get_my_partner_id() OR is_admin()
    )
  );

CREATE POLICY "flow_history_insert" ON deal_flow_history
  FOR INSERT WITH CHECK (
    deal_id IN (
      SELECT id FROM deals WHERE
        partner_id = get_my_partner_id() OR is_admin()
    )
  );

-- =============================================
-- POLICIES: commissions
-- =============================================
CREATE POLICY "commissions_select" ON commissions
  FOR SELECT USING (
    partner_id = get_my_partner_id() OR is_admin()
  );

CREATE POLICY "commissions_manage_admin" ON commissions
  FOR ALL USING (is_admin());

-- =============================================
-- POLICIES: notifications
-- =============================================
CREATE POLICY "notifications_own" ON notifications
  FOR ALL USING (user_id = auth.uid());

-- =============================================
-- POLICIES: audit_log (somente admin lê)
-- =============================================
CREATE POLICY "audit_select_admin" ON audit_log
  FOR SELECT USING (is_admin());

CREATE POLICY "audit_insert_all" ON audit_log
  FOR INSERT WITH CHECK (TRUE); -- sistema insere

-- =============================================
-- TRIGGER: atualiza updated_at automaticamente
-- =============================================
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_partners_updated_at
  BEFORE UPDATE ON partners
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_deals_updated_at
  BEFORE UPDATE ON deals
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_commissions_updated_at
  BEFORE UPDATE ON commissions
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- =============================================
-- TRIGGER: cria perfil automaticamente no signup
-- =============================================
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
  INSERT INTO profiles (id, email, full_name, role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
    COALESCE((NEW.raw_user_meta_data->>'role')::user_role, 'partner')
  );
  RETURN NEW;
END;
$$;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- =============================================
-- TRIGGER: registra histórico de mudança de status
-- =============================================
CREATE OR REPLACE FUNCTION log_deal_status_change()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  IF OLD.status IS DISTINCT FROM NEW.status THEN
    INSERT INTO deal_flow_history (deal_id, from_status, to_status, changed_by)
    VALUES (NEW.id, OLD.status, NEW.status, auth.uid());

    -- Notifica o parceiro
    INSERT INTO notifications (user_id, title, body, type, action_url)
    SELECT
      p.id,
      'Status atualizado: ' || NEW.title,
      'De "' || OLD.status || '" para "' || NEW.status || '"',
      'info',
      '/deals/' || NEW.id
    FROM partners pa
    JOIN profiles p ON p.id = pa.profile_id
    WHERE pa.id = NEW.partner_id;
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_deal_status_change
  AFTER UPDATE ON deals
  FOR EACH ROW EXECUTE FUNCTION log_deal_status_change();

-- =============================================
-- TRIGGER: calcula comissão quando deal fecha
-- =============================================
CREATE OR REPLACE FUNCTION auto_calculate_commission()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE
  v_rate DECIMAL(5,2);
  v_value DECIMAL(15,2);
BEGIN
  IF NEW.status = 'concluido' AND OLD.status != 'concluido' AND NEW.value IS NOT NULL THEN
    SELECT COALESCE(pa.commission_rate, pr.commission_rate, 5.00)
    INTO v_rate
    FROM deals d
    JOIN partners pa ON pa.id = d.partner_id
    JOIN products pr ON pr.id = d.product_id
    WHERE d.id = NEW.id;

    v_value := (NEW.value * v_rate) / 100;

    INSERT INTO commissions (deal_id, partner_id, amount, rate)
    VALUES (NEW.id, NEW.partner_id, v_value, v_rate)
    ON CONFLICT DO NOTHING;

    -- Atualiza totais do parceiro
    UPDATE partners
    SET
      total_revenue    = total_revenue + NEW.value,
      total_commission = total_commission + v_value
    WHERE id = NEW.partner_id;
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_auto_commission
  AFTER UPDATE ON deals
  FOR EACH ROW EXECUTE FUNCTION auto_calculate_commission();

-- =============================================
-- TRIGGER: conta clientes do parceiro
-- =============================================
CREATE OR REPLACE FUNCTION update_partner_client_count()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  UPDATE partners
  SET total_clients = (
    SELECT COUNT(*) FROM clients WHERE partner_id = NEW.partner_id
  )
  WHERE id = NEW.partner_id;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_partner_client_count
  AFTER INSERT ON clients
  FOR EACH ROW EXECUTE FUNCTION update_partner_client_count();

-- =============================================
-- VIEW: dashboard do parceiro
-- =============================================
CREATE OR REPLACE VIEW partner_dashboard AS
SELECT
  p.id AS partner_id,
  pr.full_name,
  pr.email,
  p.tier,
  p.commission_rate,
  p.total_clients,
  p.total_revenue,
  p.total_commission,
  p.is_verified,
  pr.referral_code,
  COUNT(DISTINCT ref.id) AS total_referred_partners,
  COUNT(DISTINCT d.id) FILTER (WHERE d.status != 'cancelado') AS total_deals,
  COUNT(DISTINCT d.id) FILTER (WHERE d.status = 'concluido') AS closed_deals,
  SUM(c.amount) FILTER (WHERE c.status = 'pendente') AS pending_commission,
  SUM(c.amount) FILTER (WHERE c.status = 'pago') AS paid_commission
FROM partners p
JOIN profiles pr ON pr.id = p.profile_id
LEFT JOIN profiles ref ON ref.referred_by = pr.id
LEFT JOIN deals d ON d.partner_id = p.id
LEFT JOIN commissions c ON c.partner_id = p.id
GROUP BY p.id, pr.full_name, pr.email, p.tier, p.commission_rate,
         p.total_clients, p.total_revenue, p.total_commission,
         p.is_verified, pr.referral_code;

-- Segurança na view
ALTER VIEW partner_dashboard OWNER TO postgres;
CREATE POLICY "partner_dashboard_own" ON partners
  FOR SELECT USING (profile_id = auth.uid() OR is_admin());
