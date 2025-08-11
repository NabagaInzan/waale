-- Script SQL pour la création des tables de la base de données
-- Application de gestion de boutique Waale

-- Table des utilisateurs principaux
CREATE TABLE users (
  id UUID PRIMARY KEY,
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(20) UNIQUE,
  full_name VARCHAR(255),
  password_hash VARCHAR(255),
  profile_image_url TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  last_login TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Table des boutiques (un utilisateur ne peut avoir qu'une seule boutique)
CREATE TABLE stores (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  store_code VARCHAR(50) NOT NULL UNIQUE, -- Code unique pour la boutique (utilisé dans les IDs)
  name VARCHAR(255) NOT NULL,
  description TEXT,
  logo_url TEXT,
  address TEXT,
  city VARCHAR(100),
  country VARCHAR(100),
  primary_color VARCHAR(20),
  secondary_color VARCHAR(20),
  accent_color VARCHAR(20),
  user_id UUID NOT NULL REFERENCES users(id) UNIQUE, -- Contrainte UNIQUE pour garantir qu'un utilisateur n'a qu'une seule boutique
  business_type VARCHAR(100), -- Type de commerce (épicerie, boutique de vêtements, etc.)
  registration_number VARCHAR(100), -- Numéro d'enregistrement commercial
  tax_id VARCHAR(100), -- Identifiant fiscal
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  CONSTRAINT store_name_unique UNIQUE (name)
);

-- Table des sous-utilisateurs (caissiers et gestionnaires d'inventaire)
CREATE TABLE sub_users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  custom_id VARCHAR(100) NOT NULL UNIQUE, -- Format: NOMBOUTIQUE-NOMBRE
  username VARCHAR(100) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(255) NOT NULL,
  role VARCHAR(50) NOT NULL CHECK (role IN ('cashier', 'inventory_manager')), -- Rôle: caissier ou gestionnaire d'inventaire
  email VARCHAR(255),
  phone VARCHAR(20),
  store_id UUID NOT NULL REFERENCES stores(id),
  created_by UUID NOT NULL REFERENCES users(id), -- Utilisateur principal qui a créé ce sous-utilisateur
  is_active BOOLEAN DEFAULT TRUE,
  last_login TIMESTAMP WITH TIME ZONE,
  permissions JSONB DEFAULT '{"can_void_sales": false, "can_apply_discounts": false, "can_view_reports": false}'::jsonb,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Table des catégories de produits
CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255) NOT NULL,
  description TEXT,
  image_url TEXT,
  color VARCHAR(20),
  store_id UUID NOT NULL REFERENCES stores(id),
  parent_category_id UUID REFERENCES categories(id), -- Pour les sous-catégories
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(store_id, name) -- Éviter les doublons de noms de catégories dans une même boutique
);

-- Table des produits
CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  custom_id VARCHAR(100) NOT NULL UNIQUE, -- Format: NOMBOUTIQUE-3PREMIERESTRENOM-NOMBRE
  name VARCHAR(255) NOT NULL,
  description TEXT,
  sku VARCHAR(50),
  barcode VARCHAR(50),
  price DECIMAL(10, 2) NOT NULL,
  cost DECIMAL(10, 2),
  tax_rate DECIMAL(5, 2) DEFAULT 0,
  discount_price DECIMAL(10, 2),
  category_id UUID REFERENCES categories(id),
  store_id UUID NOT NULL REFERENCES stores(id),
  image_url TEXT,
  weight DECIMAL(10, 3),
  weight_unit VARCHAR(10) DEFAULT 'kg',
  dimensions VARCHAR(50), -- Format: LxWxH
  brand VARCHAR(100),
  supplier_id UUID REFERENCES suppliers(id),
  min_stock_level INTEGER DEFAULT 5,
  max_stock_level INTEGER DEFAULT 100,
  is_active BOOLEAN DEFAULT TRUE,
  is_featured BOOLEAN DEFAULT FALSE,
  tags TEXT[], -- Tags pour la recherche et le filtrage
  created_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(store_id, name) -- Éviter les doublons de noms de produits dans une même boutique
);

-- Table des stocks
CREATE TABLE inventory (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID NOT NULL REFERENCES products(id),
  quantity INTEGER NOT NULL DEFAULT 0,
  low_stock_threshold INTEGER DEFAULT 10,
  reorder_point INTEGER DEFAULT 5,
  reorder_quantity INTEGER DEFAULT 20,
  location VARCHAR(100), -- Emplacement dans la boutique ou l'entrepôt
  batch_number VARCHAR(100), -- Numéro de lot
  expiry_date DATE, -- Date d'expiration (pour les produits périssables)
  store_id UUID NOT NULL REFERENCES stores(id),
  last_count_date TIMESTAMP WITH TIME ZONE,
  last_count_by UUID REFERENCES sub_users(id), -- Dernier inventaire réalisé par quel gestionnaire
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(product_id, batch_number) -- Un produit ne peut avoir qu'une entrée par lot
);

-- Table des fournisseurs
CREATE TABLE suppliers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255) NOT NULL,
  contact_name VARCHAR(255),
  email VARCHAR(255),
  phone VARCHAR(20),
  alternative_phone VARCHAR(20),
  address TEXT,
  city VARCHAR(100),
  country VARCHAR(100),
  tax_id VARCHAR(100),
  payment_terms VARCHAR(100), -- Conditions de paiement
  website VARCHAR(255),
  notes TEXT,
  rating INTEGER CHECK (rating BETWEEN 1 AND 5), -- Évaluation du fournisseur
  store_id UUID NOT NULL REFERENCES stores(id),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(store_id, name) -- Éviter les doublons de noms de fournisseurs dans une même boutique
);

-- Table des mouvements de stock
CREATE TABLE inventory_movements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID NOT NULL REFERENCES products(id),
  quantity INTEGER NOT NULL,
  type VARCHAR(20) NOT NULL CHECK (type IN ('in', 'out', 'adjustment', 'transfer', 'return', 'loss', 'damage')),
  reference VARCHAR(255), -- numéro de commande, facture, etc.
  batch_number VARCHAR(100),
  unit_cost DECIMAL(10, 2), -- Coût unitaire lors de ce mouvement
  total_cost DECIMAL(10, 2), -- Coût total de ce mouvement
  notes TEXT,
  reason VARCHAR(255), -- Raison du mouvement (surtout pour les ajustements)
  supplier_id UUID REFERENCES suppliers(id),
  performed_by UUID REFERENCES sub_users(id), -- Qui a effectué ce mouvement
  approved_by UUID REFERENCES users(id), -- Qui a approuvé ce mouvement (pour les mouvements importants)
  store_id UUID NOT NULL REFERENCES stores(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  document_url TEXT -- URL vers un document justificatif (facture, bon de livraison, etc.)
);

-- Table des clients
CREATE TABLE customers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  custom_id VARCHAR(100) UNIQUE, -- Format: NOMBOUTIQUE-CLI-NOMBRE
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255),
  phone VARCHAR(20),
  alternative_phone VARCHAR(20),
  address TEXT,
  city VARCHAR(100),
  country VARCHAR(100),
  birthday DATE,
  gender VARCHAR(10),
  loyalty_points INTEGER DEFAULT 0,
  customer_group VARCHAR(50), -- Groupe de client (VIP, régulier, etc.)
  tax_id VARCHAR(100),
  notes TEXT,
  store_id UUID NOT NULL REFERENCES stores(id),
  created_by UUID REFERENCES users(id),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  last_purchase_date TIMESTAMP WITH TIME ZONE
);

-- Table des ventes
CREATE TABLE sales (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reference VARCHAR(50) NOT NULL UNIQUE, -- Format: NOMBOUTIQUE-VTE-NOMBRE
  customer_id UUID REFERENCES customers(id),
  cashier_id UUID REFERENCES sub_users(id), -- Caissier qui a effectué la vente
  subtotal DECIMAL(10, 2) NOT NULL, -- Montant avant taxes et remises
  discount_amount DECIMAL(10, 2) DEFAULT 0, -- Montant de la remise
  discount_type VARCHAR(20) DEFAULT 'amount', -- 'amount' ou 'percentage'
  tax_amount DECIMAL(10, 2) DEFAULT 0, -- Montant des taxes
  total_amount DECIMAL(10, 2) NOT NULL, -- Montant total
  amount_paid DECIMAL(10, 2) NOT NULL, -- Montant payé
  change_amount DECIMAL(10, 2) DEFAULT 0, -- Monnaie rendue
  status VARCHAR(20) NOT NULL CHECK (status IN ('pending', 'completed', 'cancelled', 'refunded', 'partially_refunded')),
  payment_method VARCHAR(50) NOT NULL,
  payment_reference VARCHAR(100), -- Référence de paiement (numéro de transaction, etc.)
  notes TEXT,
  receipt_printed BOOLEAN DEFAULT FALSE,
  receipt_url TEXT, -- URL vers le reçu numérique
  store_id UUID NOT NULL REFERENCES stores(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  completed_at TIMESTAMP WITH TIME ZONE, -- Date et heure de finalisation de la vente
  cancelled_by UUID REFERENCES sub_users(id), -- Qui a annulé la vente
  cancellation_reason TEXT
);

-- Table des lignes de vente
CREATE TABLE sale_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  sale_id UUID NOT NULL REFERENCES sales(id),
  product_id UUID NOT NULL REFERENCES products(id),
  product_name VARCHAR(255) NOT NULL, -- Stocke le nom du produit au moment de la vente
  quantity INTEGER NOT NULL,
  unit_price DECIMAL(10, 2) NOT NULL,
  cost_price DECIMAL(10, 2), -- Coût unitaire au moment de la vente
  discount_amount DECIMAL(10, 2) DEFAULT 0,
  discount_type VARCHAR(20) DEFAULT 'amount', -- 'amount' ou 'percentage'
  tax_rate DECIMAL(5, 2) DEFAULT 0,
  tax_amount DECIMAL(10, 2) DEFAULT 0,
  subtotal DECIMAL(10, 2) NOT NULL, -- Prix avant taxes et remises
  total_price DECIMAL(10, 2) NOT NULL, -- Prix final
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  refunded BOOLEAN DEFAULT FALSE,
  refund_quantity INTEGER DEFAULT 0,
  refund_amount DECIMAL(10, 2) DEFAULT 0,
  refund_reason TEXT
);

-- Table des paramètres de la boutique
CREATE TABLE store_settings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  store_id UUID NOT NULL REFERENCES stores(id) UNIQUE,
  currency VARCHAR(10) DEFAULT 'FCFA',
  currency_symbol VARCHAR(5) DEFAULT 'FCFA',
  language VARCHAR(10) DEFAULT 'fr',
  timezone VARCHAR(50) DEFAULT 'Africa/Abidjan',
  tax_rate DECIMAL(5, 2) DEFAULT 0,
  tax_name VARCHAR(50) DEFAULT 'TVA',
  tax_number VARCHAR(50),
  receipt_header TEXT,
  receipt_footer TEXT,
  receipt_logo_url TEXT,
  receipt_show_logo BOOLEAN DEFAULT TRUE,
  enable_low_stock_alerts BOOLEAN DEFAULT TRUE,
  low_stock_threshold INTEGER DEFAULT 10,
  enable_sales_targets BOOLEAN DEFAULT FALSE,
  daily_sales_target DECIMAL(10, 2),
  monthly_sales_target DECIMAL(10, 2),
  fiscal_year_start DATE,
  inventory_method VARCHAR(20) DEFAULT 'FIFO', -- FIFO, LIFO, ou Average
  default_discount_rate DECIMAL(5, 2) DEFAULT 0,
  allow_negative_inventory BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Table des sessions de caisse
CREATE TABLE cash_register_sessions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reference VARCHAR(50) NOT NULL UNIQUE, -- Format: NOMBOUTIQUE-REG-NOMBRE
  cashier_id UUID NOT NULL REFERENCES sub_users(id),
  store_id UUID NOT NULL REFERENCES stores(id),
  opening_amount DECIMAL(10, 2) NOT NULL,
  closing_amount DECIMAL(10, 2),
  expected_amount DECIMAL(10, 2),
  difference DECIMAL(10, 2),
  status VARCHAR(20) NOT NULL CHECK (status IN ('open', 'closed', 'reconciled')),
  notes TEXT,
  opened_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
  closed_at TIMESTAMP WITH TIME ZONE,
  approved_by UUID REFERENCES users(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Table des paiements
CREATE TABLE payments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  sale_id UUID NOT NULL REFERENCES sales(id),
  amount DECIMAL(10, 2) NOT NULL,
  payment_method VARCHAR(50) NOT NULL,
  payment_reference VARCHAR(100),
  payment_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  status VARCHAR(20) NOT NULL CHECK (status IN ('completed', 'pending', 'failed', 'refunded')),
  cashier_id UUID REFERENCES sub_users(id),
  cash_register_session_id UUID REFERENCES cash_register_sessions(id),
  store_id UUID NOT NULL REFERENCES stores(id),
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Table des commandes fournisseurs
CREATE TABLE purchase_orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reference VARCHAR(50) NOT NULL UNIQUE, -- Format: NOMBOUTIQUE-PO-NOMBRE
  supplier_id UUID NOT NULL REFERENCES suppliers(id),
  status VARCHAR(20) NOT NULL CHECK (status IN ('draft', 'ordered', 'partially_received', 'received', 'cancelled')),
  order_date DATE NOT NULL,
  expected_delivery_date DATE,
  delivery_date DATE,
  subtotal DECIMAL(10, 2) NOT NULL,
  tax_amount DECIMAL(10, 2) DEFAULT 0,
  discount_amount DECIMAL(10, 2) DEFAULT 0,
  shipping_cost DECIMAL(10, 2) DEFAULT 0,
  total_amount DECIMAL(10, 2) NOT NULL,
  payment_status VARCHAR(20) CHECK (payment_status IN ('unpaid', 'partially_paid', 'paid')),
  payment_due_date DATE,
  notes TEXT,
  store_id UUID NOT NULL REFERENCES stores(id),
  created_by UUID NOT NULL REFERENCES sub_users(id),
  approved_by UUID REFERENCES users(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Table des lignes de commande fournisseur
CREATE TABLE purchase_order_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  purchase_order_id UUID NOT NULL REFERENCES purchase_orders(id),
  product_id UUID NOT NULL REFERENCES products(id),
  quantity_ordered INTEGER NOT NULL,
  quantity_received INTEGER DEFAULT 0,
  unit_cost DECIMAL(10, 2) NOT NULL,
  total_cost DECIMAL(10, 2) NOT NULL,
  tax_rate DECIMAL(5, 2) DEFAULT 0,
  tax_amount DECIMAL(10, 2) DEFAULT 0,
  discount_amount DECIMAL(10, 2) DEFAULT 0,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Création des index pour optimiser les performances
CREATE INDEX idx_products_store_id ON products(store_id);
CREATE INDEX idx_products_category_id ON products(category_id);
CREATE INDEX idx_products_custom_id ON products(custom_id);
CREATE INDEX idx_inventory_product_id ON inventory(product_id);
CREATE INDEX idx_inventory_store_id ON inventory(store_id);
CREATE INDEX idx_inventory_movements_product_id ON inventory_movements(product_id);
CREATE INDEX idx_inventory_movements_store_id ON inventory_movements(store_id);
CREATE INDEX idx_inventory_movements_type ON inventory_movements(type);
CREATE INDEX idx_sales_store_id ON sales(store_id);
CREATE INDEX idx_sales_customer_id ON sales(customer_id);
CREATE INDEX idx_sales_cashier_id ON sales(cashier_id);
CREATE INDEX idx_sales_reference ON sales(reference);
CREATE INDEX idx_sales_created_at ON sales(created_at);
CREATE INDEX idx_sales_status ON sales(status);
CREATE INDEX idx_sale_items_sale_id ON sale_items(sale_id);
CREATE INDEX idx_sale_items_product_id ON sale_items(product_id);
CREATE INDEX idx_customers_store_id ON customers(store_id);
CREATE INDEX idx_customers_custom_id ON customers(custom_id);
CREATE INDEX idx_sub_users_store_id ON sub_users(store_id);
CREATE INDEX idx_sub_users_role ON sub_users(role);
CREATE INDEX idx_sub_users_custom_id ON sub_users(custom_id);
CREATE INDEX idx_cash_register_sessions_cashier_id ON cash_register_sessions(cashier_id);
CREATE INDEX idx_cash_register_sessions_store_id ON cash_register_sessions(store_id);
CREATE INDEX idx_cash_register_sessions_status ON cash_register_sessions(status);
CREATE INDEX idx_payments_sale_id ON payments(sale_id);
CREATE INDEX idx_payments_cash_register_session_id ON payments(cash_register_session_id);
CREATE INDEX idx_purchase_orders_supplier_id ON purchase_orders(supplier_id);
CREATE INDEX idx_purchase_orders_store_id ON purchase_orders(store_id);
CREATE INDEX idx_purchase_orders_status ON purchase_orders(status);
CREATE INDEX idx_purchase_order_items_purchase_order_id ON purchase_order_items(purchase_order_id);
CREATE INDEX idx_purchase_order_items_product_id ON purchase_order_items(product_id);

-- Fonction pour mettre à jour le timestamp 'updated_at'
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers pour mettre à jour automatiquement le champ 'updated_at'
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_stores_updated_at BEFORE UPDATE ON stores FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_categories_updated_at BEFORE UPDATE ON categories FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_products_updated_at BEFORE UPDATE ON products FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_inventory_updated_at BEFORE UPDATE ON inventory FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_suppliers_updated_at BEFORE UPDATE ON suppliers FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_customers_updated_at BEFORE UPDATE ON customers FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_sales_updated_at BEFORE UPDATE ON sales FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_store_settings_updated_at BEFORE UPDATE ON store_settings FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_sub_users_updated_at BEFORE UPDATE ON sub_users FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_payments_updated_at BEFORE UPDATE ON payments FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_purchase_orders_updated_at BEFORE UPDATE ON purchase_orders FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_purchase_order_items_updated_at BEFORE UPDATE ON purchase_order_items FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

-- Fonction pour générer des IDs personnalisés
CREATE OR REPLACE FUNCTION generate_custom_id(store_code TEXT, prefix TEXT, table_name TEXT)
RETURNS TEXT AS $$
DECLARE
  counter INTEGER;
  new_id TEXT;
BEGIN
  -- Récupérer le compteur actuel ou initialiser à 1
  EXECUTE format('SELECT COALESCE(MAX(CAST(SUBSTRING(custom_id FROM POSITION(''-'' IN custom_id, POSITION(''-'' IN custom_id) + 1) + 1 FOR LENGTH(custom_id)) AS INTEGER)), 0) + 1 FROM %I WHERE custom_id LIKE $1', table_name)
  INTO counter
  USING store_code || '-' || prefix || '-%';
  
  -- Générer le nouvel ID
  new_id := store_code || '-' || prefix || '-' || counter;
  
  RETURN new_id;
END;
$$ LANGUAGE plpgsql;

-- Trigger pour générer automatiquement les IDs personnalisés pour les produits
CREATE OR REPLACE FUNCTION generate_product_custom_id()
RETURNS TRIGGER AS $$
DECLARE
  store_code TEXT;
  product_prefix TEXT;
BEGIN
  -- Récupérer le code de la boutique
  SELECT s.store_code INTO store_code
  FROM stores s
  WHERE s.id = NEW.store_id;
  
  -- Générer le préfixe du produit (3 premières lettres du nom)
  product_prefix := UPPER(SUBSTRING(NEW.name FROM 1 FOR 3));
  
  -- Générer l'ID personnalisé
  NEW.custom_id := generate_custom_id(store_code, product_prefix, 'products');
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_product_custom_id
BEFORE INSERT ON products
FOR EACH ROW
WHEN (NEW.custom_id IS NULL)
EXECUTE PROCEDURE generate_product_custom_id();

-- Trigger pour générer automatiquement les IDs personnalisés pour les sous-utilisateurs
CREATE OR REPLACE FUNCTION generate_subuser_custom_id()
RETURNS TRIGGER AS $$
DECLARE
  store_code TEXT;
BEGIN
  -- Récupérer le code de la boutique
  SELECT s.store_code INTO store_code
  FROM stores s
  WHERE s.id = NEW.store_id;
  
  -- Générer l'ID personnalisé
  NEW.custom_id := generate_custom_id(store_code, '', 'sub_users');
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_subuser_custom_id
BEFORE INSERT ON sub_users
FOR EACH ROW
WHEN (NEW.custom_id IS NULL)
EXECUTE PROCEDURE generate_subuser_custom_id();

-- Trigger pour générer automatiquement les IDs personnalisés pour les clients
CREATE OR REPLACE FUNCTION generate_customer_custom_id()
RETURNS TRIGGER AS $$
DECLARE
  store_code TEXT;
BEGIN
  -- Récupérer le code de la boutique
  SELECT s.store_code INTO store_code
  FROM stores s
  WHERE s.id = NEW.store_id;
  
  -- Générer l'ID personnalisé
  NEW.custom_id := generate_custom_id(store_code, 'CLI', 'customers');
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_customer_custom_id
BEFORE INSERT ON customers
FOR EACH ROW
WHEN (NEW.custom_id IS NULL)
EXECUTE PROCEDURE generate_customer_custom_id();

-- Trigger pour générer automatiquement les références de vente
CREATE OR REPLACE FUNCTION generate_sale_reference()
RETURNS TRIGGER AS $$
DECLARE
  store_code TEXT;
BEGIN
  -- Récupérer le code de la boutique
  SELECT s.store_code INTO store_code
  FROM stores s
  WHERE s.id = NEW.store_id;
  
  -- Générer la référence
  NEW.reference := generate_custom_id(store_code, 'VTE', 'sales');
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_sale_reference
BEFORE INSERT ON sales
FOR EACH ROW
WHEN (NEW.reference IS NULL)
EXECUTE PROCEDURE generate_sale_reference();
