-- PartnerScout AI Seed Data
-- Description: Sample data for development and testing
-- WARNING: Only run this in development environments

-- =============================================================================
-- SAMPLE DISCOVERY JOB
-- =============================================================================

INSERT INTO discovery_jobs (id, brand_description, reference_profiles, status)
VALUES (
    '11111111-1111-1111-1111-111111111111',
    'Sustainable fashion brand focused on minimalist aesthetics, eco-friendly materials, and slow fashion movement. Target audience: conscious consumers aged 25-40 who value quality over quantity.',
    ARRAY[
        'https://instagram.com/everlane',
        'https://instagram.com/reformation',
        'https://instagram.com/patagonia',
        'https://instagram.com/eileen_fisher',
        'https://instagram.com/kotn'
    ],
    'completed'
);

-- =============================================================================
-- SAMPLE BRAND DNA
-- =============================================================================

INSERT INTO brand_dna (job_id, hashtags, keywords)
VALUES (
    '11111111-1111-1111-1111-111111111111',
    ARRAY['#sustainablefashion', '#slowfashion', '#ethicalfashion', '#minimalist', '#ecofriendly', '#consciousfashion', '#capsulewardrobe'],
    ARRAY['sustainable', 'minimalist', 'ethical', 'organic', 'timeless', 'quality', 'transparency', 'eco-conscious', 'neutral tones', 'clean lines']
);

-- =============================================================================
-- SAMPLE DISCOVERED PROFILES
-- =============================================================================

-- Profile 1: High match
INSERT INTO discovered_profiles (id, job_id, instagram_url, username, followers, status)
VALUES (
    'aaaa1111-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
    '11111111-1111-1111-1111-111111111111',
    'https://instagram.com/the_sustainable_closet',
    'the_sustainable_closet',
    45200,
    'done'
);

INSERT INTO profile_scores (profile_id, score, aesthetic_match, engagement_quality, reasoning)
VALUES (
    'aaaa1111-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
    92,
    95,
    88,
    '{
        "summary": "Excellent match for sustainable fashion brand partnership",
        "aesthetic_notes": "Clean, minimalist feed with neutral color palette. High-quality product photography.",
        "engagement_notes": "Strong community engagement with meaningful comments. 3.2% engagement rate.",
        "brand_alignment": "Perfect alignment with slow fashion and sustainability values",
        "recommendation": "Highly recommended for partnership outreach"
    }'::jsonb
);

INSERT INTO profile_contacts (profile_id, email, source)
VALUES (
    'aaaa1111-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
    'hello@sustainablecloset.com',
    'bio'
);

-- Profile 2: Good match
INSERT INTO discovered_profiles (id, job_id, instagram_url, username, followers, status)
VALUES (
    'bbbb2222-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
    '11111111-1111-1111-1111-111111111111',
    'https://instagram.com/minimal_wardrobe',
    'minimal_wardrobe',
    28700,
    'done'
);

INSERT INTO profile_scores (profile_id, score, aesthetic_match, engagement_quality, reasoning)
VALUES (
    'bbbb2222-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
    78,
    82,
    74,
    '{
        "summary": "Good match with strong minimalist aesthetic",
        "aesthetic_notes": "Consistent minimal aesthetic, slightly more colorful than ideal",
        "engagement_notes": "Decent engagement with authentic audience. 2.8% engagement rate.",
        "brand_alignment": "Good alignment with minimalism, less focus on sustainability messaging",
        "recommendation": "Recommended for consideration"
    }'::jsonb
);

INSERT INTO profile_contacts (profile_id, email, source)
VALUES (
    'bbbb2222-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
    'collab@minimalwardrobe.co',
    'linktree'
);

-- Profile 3: Moderate match
INSERT INTO discovered_profiles (id, job_id, instagram_url, username, followers, status)
VALUES (
    'cccc3333-cccc-cccc-cccc-cccccccccccc',
    '11111111-1111-1111-1111-111111111111',
    'https://instagram.com/eco_boutique_ny',
    'eco_boutique_ny',
    15400,
    'done'
);

INSERT INTO profile_scores (profile_id, score, aesthetic_match, engagement_quality, reasoning)
VALUES (
    'cccc3333-cccc-cccc-cccc-cccccccccccc',
    65,
    60,
    70,
    '{
        "summary": "Moderate match with potential",
        "aesthetic_notes": "Eco-focused but aesthetic is more vibrant than minimalist",
        "engagement_notes": "Good local engagement, authentic community. 3.5% engagement rate.",
        "brand_alignment": "Strong sustainability values but different visual style",
        "recommendation": "Consider for local market initiatives"
    }'::jsonb
);

INSERT INTO profile_contacts (profile_id, email, source)
VALUES (
    'cccc3333-cccc-cccc-cccc-cccccccccccc',
    NULL,
    NULL
);

-- Profile 4: Still processing
INSERT INTO discovered_profiles (id, job_id, instagram_url, username, followers, status)
VALUES (
    'dddd4444-dddd-dddd-dddd-dddddddddddd',
    '11111111-1111-1111-1111-111111111111',
    'https://instagram.com/conscious_style_co',
    'conscious_style_co',
    52100,
    'processing'
);

-- Profile 5: New (not yet processed)
INSERT INTO discovered_profiles (id, job_id, instagram_url, username, followers, status)
VALUES (
    'eeee5555-eeee-eeee-eeee-eeeeeeeeeeee',
    '11111111-1111-1111-1111-111111111111',
    'https://instagram.com/green_threads',
    'green_threads',
    8900,
    'new'
);

-- Profile 6: Skipped (below threshold)
INSERT INTO discovered_profiles (id, job_id, instagram_url, username, followers, status)
VALUES (
    'ffff6666-ffff-ffff-ffff-ffffffffffff',
    '11111111-1111-1111-1111-111111111111',
    'https://instagram.com/fast_fashion_deals',
    'fast_fashion_deals',
    125000,
    'skipped'
);

INSERT INTO profile_scores (profile_id, score, aesthetic_match, engagement_quality, reasoning)
VALUES (
    'ffff6666-ffff-ffff-ffff-ffffffffffff',
    25,
    20,
    30,
    '{
        "summary": "Poor match - contradicts brand values",
        "aesthetic_notes": "Cluttered feed with promotional content, no cohesive aesthetic",
        "engagement_notes": "Low quality engagement, many bot comments",
        "brand_alignment": "Fast fashion focus contradicts sustainability values",
        "recommendation": "Not recommended - skip"
    }'::jsonb
);

-- =============================================================================
-- SECOND SAMPLE JOB (In Progress)
-- =============================================================================

INSERT INTO discovery_jobs (id, brand_description, reference_profiles, status)
VALUES (
    '22222222-2222-2222-2222-222222222222',
    'Artisanal coffee brand with focus on single-origin beans, specialty brewing, and cafe culture. Modern, urban aesthetic targeting coffee enthusiasts aged 22-35.',
    ARRAY[
        'https://instagram.com/bluebottlecoffee',
        'https://instagram.com/intelligentsiacoffee',
        'https://instagram.com/stumptown'
    ],
    'discovering'
);

INSERT INTO brand_dna (job_id, hashtags, keywords)
VALUES (
    '22222222-2222-2222-2222-222222222222',
    ARRAY['#specialtycoffee', '#singleorigin', '#coffeeculture', '#thirdwave', '#pourover', '#coffeelover'],
    ARRAY['artisanal', 'single-origin', 'specialty', 'craft', 'urban', 'modern', 'brewing', 'roastery']
);

