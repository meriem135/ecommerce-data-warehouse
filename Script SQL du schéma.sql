-- 1. Table Dim_Date
CREATE TABLE Dim_Date (
    date_id SERIAL PRIMARY KEY,
    date_complete DATE UNIQUE,
    jour INT,
    mois INT,
    annee INT,
    trimestre INT,
    semestre INT,
    jour_semaine VARCHAR(20),
    mois_nom VARCHAR(20),
    est_weekend BOOLEAN
);

-- 2. Table Dim_Client
CREATE TABLE Dim_Client (
    client_id INT PRIMARY KEY,
    email VARCHAR(150),
    prenom VARCHAR(50),
    nom VARCHAR(50),
    telephone VARCHAR(50),
    date_naissance DATE,
    genre VARCHAR(10),
    pays VARCHAR(50),
    ville VARCHAR(50),
    code_postal VARCHAR(20),
    adresse TEXT,
    date_inscription DATE,
    segment_client VARCHAR(50),
    consentement_marketing BOOLEAN
);

-- 3. Table Dim_Produit
CREATE TABLE Dim_Produit (
    produit_id INT PRIMARY KEY,
    nom_produit VARCHAR(200),
    categorie_id INT,
    nom_categorie VARCHAR(100),
    categorie_parent VARCHAR(100),
    marque VARCHAR(100),
    prix DECIMAL(10,2),
    cout DECIMAL(10,2),
    stock_quantite INT,
    poids_kg DECIMAL(8,2),
    est_actif BOOLEAN
);

-- 4. Table Dim_Statut_Commande
CREATE TABLE Dim_Statut_Commande (
    statut_id SERIAL PRIMARY KEY,
    code_statut VARCHAR(20) UNIQUE,
    libelle_statut VARCHAR(50)
);

-- 5. Table Dim_Mode_Paiement
CREATE TABLE Dim_Mode_Paiement (
    mode_paiement_id SERIAL PRIMARY KEY,
    mode_paiement VARCHAR(50) UNIQUE
);

-- 6. Table de faits Fact_Ventes
CREATE TABLE Fact_Ventes (
    ventes_id SERIAL PRIMARY KEY,
    date_id INT REFERENCES Dim_Date(date_id),
    client_id INT REFERENCES Dim_Client(client_id),
    produit_id INT REFERENCES Dim_Produit(produit_id),
    statut_id INT REFERENCES Dim_Statut_Commande(statut_id),
    mode_paiement_id INT REFERENCES Dim_Mode_Paiement(mode_paiement_id),
    order_id INT,
    order_item_id INT,
    quantite INT,
    prix_unitaire DECIMAL(10,2),
    montant_ligne DECIMAL(10,2),
    remise DECIMAL(10,2),
    montant_net DECIMAL(10,2),
    created_at TIMESTAMP
);



-- Tables temporaires pour importer les CSV
CREATE TABLE temp_orders (
    order_id INT,
    customer_id INT,
    order_date TIMESTAMP,
    status VARCHAR(50),
    payment_method VARCHAR(50),
    shipping_address TEXT,
    billing_address TEXT,
    discount_amount DECIMAL(10,2),
    tax_amount DECIMAL(10,2),
    shipping_cost DECIMAL(10,2),
    total_amount DECIMAL(10,2),
    currency VARCHAR(10),
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    subtotal DECIMAL(10,2)
);

CREATE TABLE temp_order_items (
    order_item_id INT,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    line_total DECIMAL(10,2),
    discount_amount DECIMAL(10,2)
);

CREATE TABLE temp_customers (
    customer_id INT,
    email VARCHAR(150),
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    phone VARCHAR(50),  -- Augmenté à 50 pour être sûr
    date_of_birth DATE,
    gender VARCHAR(10),
    country VARCHAR(50),
    city VARCHAR(50),
    postal_code VARCHAR(20),
    address TEXT,
    registration_date TIMESTAMP,
    last_login TIMESTAMP,
    is_active BOOLEAN,
    customer_segment VARCHAR(50),
    marketing_consent BOOLEAN
);
CREATE TABLE temp_products (
    product_id INT,
    product_name VARCHAR(200),
    category_id INT,
    brand VARCHAR(100),
    price DECIMAL(10,2),
    cost DECIMAL(10,2),
    stock_quantity INT,
    weight_kg DECIMAL(8,2),
    dimensions VARCHAR(50),
    description TEXT,
    is_active BOOLEAN,
    created_at TIMESTAMP
);

CREATE TABLE temp_categories (
    category_id INT,
    category_name VARCHAR(100),
    parent_category VARCHAR(100),
    created_at TIMESTAMP
);



-- Remplir Dim_Statut_Commande (valeurs fixes)
INSERT INTO Dim_Statut_Commande (code_statut, libelle_statut) VALUES
('Completed', 'Terminée'),
('Refunded', 'Remboursée'),
('Cancelled', 'Annulée'),
('Pending', 'En attente'),
('Shipped', 'Expédiée'),
('Processing', 'En traitement');

-- Remplir Dim_Mode_Paiement (valeurs fixes)  
INSERT INTO Dim_Mode_Paiement (mode_paiement) VALUES
('Digital Wallet'),
('Cash on Delivery'),
('PayPal'),
('Credit Card'),
('Bank Transfer'),
('Debit Card');

-- Remplir Dim_Client à partir de temp_customers
INSERT INTO Dim_Client (
    client_id, email, prenom, nom, telephone, date_naissance, 
    genre, pays, ville, code_postal, adresse, date_inscription, 
    segment_client, consentement_marketing
)
SELECT 
    customer_id,
    email,
    first_name,
    last_name, 
    phone,
    date_of_birth,
    gender,
    country,
    city,
    postal_code,
    address,
    DATE(registration_date),
    customer_segment,
    marketing_consent
FROM temp_customers;

-- Remplir Dim_Produit (avec jointure categories)
INSERT INTO Dim_Produit (
    produit_id, nom_produit, categorie_id, nom_categorie, 
    categorie_parent, marque, prix, cout, stock_quantite, 
    poids_kg, est_actif
)
SELECT 
    p.product_id,
    p.product_name,
    p.category_id,
    c.category_name,
    c.parent_category,
    p.brand,
    p.price,
    p.cost,
    p.stock_quantity,
    p.weight_kg,
    p.is_active
FROM temp_products p
LEFT JOIN temp_categories c ON p.category_id = c.category_id;

-- Générer Dim_Date automatiquement à partir des commandes
INSERT INTO Dim_Date (
    date_complete, jour, mois, annee, trimestre, semestre, 
    jour_semaine, mois_nom, est_weekend
)
SELECT DISTINCT
    DATE(order_date),
    EXTRACT(DAY FROM DATE(order_date)),
    EXTRACT(MONTH FROM DATE(order_date)), 
    EXTRACT(YEAR FROM DATE(order_date)),
    EXTRACT(QUARTER FROM DATE(order_date)),
    CASE WHEN EXTRACT(MONTH FROM DATE(order_date)) <= 6 THEN 1 ELSE 2 END,
    TO_CHAR(DATE(order_date), 'Day'),
    TO_CHAR(DATE(order_date), 'Month'),
    EXTRACT(DOW FROM DATE(order_date)) IN (0,6)
FROM temp_orders;


-- Remplir Fact_Ventes
INSERT INTO Fact_Ventes (
    date_id, client_id, produit_id, statut_id, mode_paiement_id,
    order_id, order_item_id, quantite, prix_unitaire, montant_ligne,
    remise, montant_net, created_at
)
SELECT 
    dd.date_id,
    dc.client_id,
    dp.produit_id,
    ds.statut_id,
    dm.mode_paiement_id,
    oi.order_id,
    oi.order_item_id,
    oi.quantity,
    oi.unit_price,
    oi.line_total,
    COALESCE(oi.discount_amount, 0),
    oi.line_total - COALESCE(oi.discount_amount, 0),
    o.order_date
FROM temp_order_items oi
JOIN temp_orders o ON oi.order_id = o.order_id
JOIN Dim_Client dc ON o.customer_id = dc.client_id
JOIN Dim_Produit dp ON oi.product_id = dp.produit_id
JOIN Dim_Date dd ON DATE(o.order_date) = dd.date_complete
JOIN Dim_Statut_Commande ds ON o.status = ds.code_statut
JOIN Dim_Mode_Paiement dm ON o.payment_method = dm.mode_paiement;

-- VÉRIFICATION COMPLÈTE DU DATA WAREHOUSE
SELECT 
    'Dim_Client' as table_name, 
    COUNT(*) as nb_lignes 
FROM Dim_Client
UNION ALL
SELECT 'Dim_Produit', COUNT(*) FROM Dim_Produit
UNION ALL
SELECT 'Dim_Date', COUNT(*) FROM Dim_Date
UNION ALL
SELECT 'Dim_Statut_Commande', COUNT(*) FROM Dim_Statut_Commande
UNION ALL
SELECT 'Dim_Mode_Paiement', COUNT(*) FROM Dim_Mode_Paiement
UNION ALL
SELECT 'Fact_Ventes', COUNT(*) FROM Fact_Ventes;


-- Vérifier quelques lignes de Fact_Ventes avec les dimensions
SELECT 
    fv.ventes_id,
    fv.order_id,
    dc.prenom || ' ' || dc.nom as client,
    dp.nom_produit as produit,
    dd.date_complete,
    ds.libelle_statut as statut,
    dm.mode_paiement,
    fv.quantite,
    fv.montant_net
FROM Fact_Ventes fv
JOIN Dim_Client dc ON fv.client_id = dc.client_id
JOIN Dim_Produit dp ON fv.produit_id = dp.produit_id
JOIN Dim_Date dd ON fv.date_id = dd.date_id
JOIN Dim_Statut_Commande ds ON fv.statut_id = ds.statut_id
JOIN Dim_Mode_Paiement dm ON fv.mode_paiement_id = dm.mode_paiement_id
LIMIT 10;


-- Des requêtes OLAP

-- Analyse temporelle simple : CA par mois
SELECT 
    dd.annee,
    dd.mois_nom,
    SUM(fv.montant_net) AS chiffre_affaires,
    COUNT(DISTINCT fv.order_id) AS nb_commandes
FROM Fact_Ventes fv
JOIN Dim_Date dd ON fv.date_id = dd.date_id
GROUP BY dd.annee, dd.mois_nom, dd.mois
ORDER BY dd.annee, dd.mois;

-- Segmentation clients par valeur (Recency, Frequency, Monetary)
WITH rfm AS (
    SELECT 
        dc.client_id,
        dc.prenom || ' ' || dc.nom AS client,
        MAX(dd.date_complete) AS derniere_commande,
        COUNT(DISTINCT fv.order_id) AS nb_commandes,
        SUM(fv.montant_net) AS ca_total
    FROM Fact_Ventes fv
    JOIN Dim_Client dc ON fv.client_id = dc.client_id
    JOIN Dim_Date dd ON fv.date_id = dd.date_id
    GROUP BY dc.client_id, dc.prenom, dc.nom
)
SELECT 
    client,
    derniere_commande,
    nb_commandes,
    ca_total,
    CASE 
        WHEN derniere_commande >= CURRENT_DATE - INTERVAL '30 days' THEN 'Actif'
        WHEN derniere_commande >= CURRENT_DATE - INTERVAL '90 days' THEN 'Moyen'
        ELSE 'Inactif'
    END AS segment_activite,
    CASE 
        WHEN ca_total > 1000 THEN 'VIP'
        WHEN ca_total > 500 THEN 'Fidèle'
        ELSE 'Standard'
    END AS segment_valeur
FROM rfm
ORDER BY ca_total DESC
LIMIT 15;

-- Les 10 produits les plus vendus
SELECT 
    dp.nom_produit,
    dp.marque,
    dp.nom_categorie,
    SUM(fv.quantite) AS quantite_vendue,
    SUM(fv.montant_net) AS ca_total
FROM Fact_Ventes fv
JOIN Dim_Produit dp ON fv.produit_id = dp.produit_id
GROUP BY dp.nom_produit, dp.marque, dp.nom_categorie
ORDER BY quantite_vendue DESC
LIMIT 10;


-- Évolution avec calcul de croissance mois par mois
WITH monthly_data AS (
    SELECT 
        dd.annee,
        dd.mois,
        dd.mois_nom,
        SUM(fv.montant_net) AS ca_mensuel,
        LAG(SUM(fv.montant_net)) OVER (ORDER BY dd.annee, dd.mois) AS ca_mois_precedent
    FROM Fact_Ventes fv
    JOIN Dim_Date dd ON fv.date_id = dd.date_id
    GROUP BY dd.annee, dd.mois, dd.mois_nom
)
SELECT 
    annee,
    mois_nom,
    ca_mensuel,
    ca_mois_precedent,
    ROUND(
        ((ca_mensuel - COALESCE(ca_mois_precedent, 0)) / 
        NULLIF(COALESCE(ca_mois_precedent, 1), 0)) * 100, 2
    ) AS taux_croissance
FROM monthly_data
ORDER BY annee, mois;


-- Répartition des commandes par statut
SELECT 
    ds.libelle_statut,
    COUNT(*) AS nb_commandes,
    SUM(fv.montant_net) AS montant_total
FROM Fact_Ventes fv
JOIN Dim_Statut_Commande ds ON fv.statut_id = ds.statut_id
GROUP BY ds.libelle_statut
ORDER BY nb_commandes DESC;

-- Rentabilité et comportement par canal de paiement
SELECT 
    dm.mode_paiement,
    COUNT(*) AS nb_transactions,
    SUM(fv.montant_net) AS ca_total,
    AVG(fv.montant_net) AS panier_moyen,
    SUM(fv.remise) AS total_remises,
    ROUND(AVG(fv.remise), 2) AS remise_moyenne,
    ROUND((SUM(fv.remise) / SUM(fv.montant_net + fv.remise)) * 100, 2) AS taux_remise
FROM Fact_Ventes fv
JOIN Dim_Mode_Paiement dm ON fv.mode_paiement_id = dm.mode_paiement_id
GROUP BY dm.mode_paiement
ORDER BY ca_total DESC;

-- Analyse du portefeuille produits par rentabilité
SELECT 
    dp.nom_categorie,
    COUNT(DISTINCT dp.produit_id) AS nb_produits,
    SUM(fv.montant_net) AS ca_categorie,
    SUM(fv.montant_net - (fv.quantite * dp.cout)) AS marge_categorie,
    ROUND(
        (SUM(fv.montant_net - (fv.quantite * dp.cout)) / SUM(fv.montant_net)) * 100, 2
    ) AS taux_marge,
    -- Classement stratégique
    CASE 
        WHEN SUM(fv.montant_net) > 10000 AND 
             (SUM(fv.montant_net - (fv.quantite * dp.cout)) / SUM(fv.montant_net)) > 0.3 
        THEN ' Produits Stars'
        WHEN SUM(fv.montant_net) > 10000 THEN ' Gros volume'
        WHEN (SUM(fv.montant_net - (fv.quantite * dp.cout)) / SUM(fv.montant_net)) > 0.4 
        THEN ' Haute marge'
        ELSE ' Produits standard'
    END AS segment_strategique
FROM Fact_Ventes fv
JOIN Dim_Produit dp ON fv.produit_id = dp.produit_id
GROUP BY dp.nom_categorie
ORDER BY ca_categorie DESC;



