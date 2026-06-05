-- ================================================
-- MAHALLA APP — SUPABASE SQL SCHEMA
-- supabase.com → SQL Editor → Bu faylni joylashtir
-- ================================================

-- GEO
CREATE TABLE regions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name_uz TEXT NOT NULL,
  code VARCHAR(10) UNIQUE NOT NULL
);

CREATE TABLE districts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  region_id UUID REFERENCES regions(id),
  name_uz TEXT NOT NULL,
  latitude DECIMAL(10,8),
  longitude DECIMAL(11,8)
);

CREATE TABLE neighborhoods (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  district_id UUID REFERENCES districts(id),
  name_uz TEXT NOT NULL,
  type VARCHAR(20) DEFAULT 'mahalla'
);

-- PROFILES
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  phone VARCHAR(15),
  full_name TEXT,
  avatar_url TEXT,
  district_id UUID REFERENCES districts(id),
  neighborhood_id UUID REFERENCES neighborhoods(id),
  role VARCHAR(20) DEFAULT 'user',
  is_blocked BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION create_profile()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO profiles(id, phone) VALUES(NEW.id, NEW.phone);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION create_profile();

-- CATEGORIES
CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  parent_id UUID REFERENCES categories(id),
  name_uz TEXT NOT NULL,
  icon TEXT,
  type VARCHAR(30),
  sort_order INT DEFAULT 0,
  color VARCHAR(10)
);

INSERT INTO categories (name_uz, icon, type, sort_order) VALUES
('Elektronika', '📱', 'marketplace', 1),
('Kiyim-kechak', '👕', 'marketplace', 2),
('Uy-joy', '🏠', 'real_estate', 3),
('Avtomobil', '🚗', 'auto', 4),
('Yer uchastkasi', '🌱', 'land', 5),
('Ijara', '🔑', 'rental', 6),
('Xizmatlar', '🔧', 'services', 7),
('Ish o''rinlari', '💼', 'jobs', 8),
('Hayvonlar', '🐾', 'marketplace', 9),
('Boshqa', '📦', 'marketplace', 10);

-- LISTINGS
CREATE TABLE listings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  author_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  business_id UUID,
  district_id UUID REFERENCES districts(id) NOT NULL,
  category_id UUID REFERENCES categories(id),
  title TEXT NOT NULL,
  description TEXT,
  price DECIMAL(15,2),
  currency VARCHAR(5) DEFAULT 'UZS',
  price_type VARCHAR(20) DEFAULT 'fixed',
  condition VARCHAR(20) DEFAULT 'used',
  images TEXT[] DEFAULT '{}',
  phone VARCHAR(15),
  address TEXT,
  latitude DECIMAL(10,8),
  longitude DECIMAL(11,8),
  status VARCHAR(20) DEFAULT 'active',
  is_top BOOLEAN DEFAULT FALSE,
  is_premium BOOLEAN DEFAULT FALSE,
  view_count INT DEFAULT 0,
  expires_at TIMESTAMPTZ DEFAULT NOW() + INTERVAL '30 days',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_listings_district ON listings(district_id);
CREATE INDEX idx_listings_status ON listings(status);
CREATE INDEX idx_listings_category ON listings(category_id);
CREATE INDEX idx_listings_top ON listings(is_top DESC, created_at DESC);

-- BUSINESSES
CREATE TABLE businesses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  district_id UUID REFERENCES districts(id),
  category_id UUID REFERENCES categories(id),
  name TEXT NOT NULL,
  description TEXT,
  logo_url TEXT,
  cover_url TEXT,
  phone VARCHAR(15),
  address TEXT,
  latitude DECIMAL(10,8),
  longitude DECIMAL(11,8),
  working_hours JSONB DEFAULT '{}',
  is_verified BOOLEAN DEFAULT FALSE,
  is_premium BOOLEAN DEFAULT FALSE,
  rating DECIMAL(3,2) DEFAULT 0,
  review_count INT DEFAULT 0,
  view_count INT DEFAULT 0,
  plan VARCHAR(20) DEFAULT 'free',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- STORIES
CREATE TABLE stories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  author_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  business_id UUID REFERENCES businesses(id),
  district_id UUID REFERENCES districts(id) NOT NULL,
  type VARCHAR(10) DEFAULT 'photo',
  media_url TEXT NOT NULL,
  thumbnail_url TEXT,
  caption TEXT,
  is_ad BOOLEAN DEFAULT FALSE,
  view_count INT DEFAULT 0,
  expires_at TIMESTAMPTZ DEFAULT NOW() + INTERVAL '24 hours',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- CONVERSATIONS
CREATE TABLE conversations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  listing_id UUID REFERENCES listings(id),
  buyer_id UUID REFERENCES profiles(id),
  seller_id UUID REFERENCES profiles(id),
  last_message TEXT,
  last_message_at TIMESTAMPTZ DEFAULT NOW(),
  buyer_unread INT DEFAULT 0,
  seller_unread INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(listing_id, buyer_id)
);

-- MESSAGES
CREATE TABLE messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id UUID REFERENCES conversations(id) ON DELETE CASCADE,
  sender_id UUID REFERENCES profiles(id),
  body TEXT,
  media_url TEXT,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- PAYMENTS
CREATE TABLE payments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES profiles(id),
  type VARCHAR(30),
  provider VARCHAR(20),
  amount DECIMAL(15,2),
  status VARCHAR(20) DEFAULT 'pending',
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  paid_at TIMESTAMPTZ
);

-- NOTIFICATIONS
CREATE TABLE notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  type VARCHAR(30),
  title TEXT,
  body TEXT,
  data JSONB DEFAULT '{}',
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ROW LEVEL SECURITY
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE listings ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "profiles_own" ON profiles USING (id = auth.uid());
CREATE POLICY "listings_view" ON listings FOR SELECT USING (status = 'active' OR author_id = auth.uid());
CREATE POLICY "listings_own" ON listings FOR ALL USING (author_id = auth.uid());
CREATE POLICY "messages_own" ON messages FOR SELECT USING (sender_id = auth.uid() OR conversation_id IN (SELECT id FROM conversations WHERE buyer_id = auth.uid() OR seller_id = auth.uid()));
CREATE POLICY "notifs_own" ON notifications USING (user_id = auth.uid());

-- STORAGE BUCKET (Storage → New Bucket)
-- Name: public, Public: YES

-- GEO DATA — Oqdaryo
INSERT INTO regions (name_uz, code) VALUES ('Samarqand viloyati', 'SAM');

WITH r AS (SELECT id FROM regions WHERE code = 'SAM')
INSERT INTO districts (region_id, name_uz, latitude, longitude)
SELECT r.id, d.name, d.lat, d.lng FROM r,
(VALUES ('Oqdaryo tumani', 40.0000, 64.9000), ('Samarqand shahri', 39.6542, 66.9597), ('Kattaqo''rg''on', 39.9000, 65.9833), ('Bulung''ur', 39.7667, 67.2667), ('Ishtixon', 39.9167, 66.4833)) AS d(name, lat, lng);

WITH dist AS (SELECT id FROM districts WHERE name_uz = 'Oqdaryo tumani')
INSERT INTO neighborhoods (district_id, name_uz, type)
SELECT dist.id, n.name, n.type FROM dist,
(VALUES ('Oqdaryo shahri', 'shahar'), ('Dahbed MFY', 'mahalla'), ('Toshbuloq MFY', 'mahalla'), ('Qo''shrabot MFY', 'mahalla'), ('Yangi hayot MFY', 'mahalla'), ('Guliston MFY', 'mahalla')) AS n(name, type);
