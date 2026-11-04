-- ═══════════════════════════════════════════════════════════════════
-- Nexus 101 — Migration 0025: IFP free videos, instructor reassignment,
-- Eng IFP pricing and bundles
-- Run in the Supabase SQL editor (RLS blocks anon-key writes).
-- ═══════════════════════════════════════════════════════════════════
-- Course ids:  Eng Math 1 = ...16, Eng Sci 1 = ...17, Applied Eng Sci (CS) = ...18,
--              Eng Math 2 = ...19, Eng Sci 2 = ...1a, Chemistry 1 = ...1b,
--              Biology 1 = ...1c, Level 4 Eng Math = ...1f
-- Instructor ids: Adham = c1...19, Farag = c1...20

BEGIN;

-- ── PART A: free revision videos (existing values keep the ?si= suffix) ──
UPDATE courses SET free_revision_youtube_url = 'https://youtu.be/LqXYz01MbTo?si=4Xti81Ru3qnU_Pm7' WHERE id = 'b1000000-0000-0000-0000-000000000017'; -- Eng Science 1
UPDATE courses SET free_revision_youtube_url = 'https://youtu.be/r8zjzg7Gvs0?si=7Ov7srOCy_P2sAH-' WHERE id = 'b1000000-0000-0000-0000-000000000016'; -- Eng Math 1
UPDATE courses SET free_revision_youtube_url = 'https://youtu.be/ccSZHFz8Vzg?si=RUmUuKMpGJ2jPO_1' WHERE id = 'b1000000-0000-0000-0000-00000000001b'; -- Chemistry 1
UPDATE courses SET free_revision_youtube_url = 'https://youtu.be/oClUl3zxWUM?si=ykX8EzBrtuEnd75T' WHERE id = 'b1000000-0000-0000-0000-00000000001c'; -- Biology 1

-- ── PART B: instructors ─────────────────────────────────────────────
DELETE FROM course_instructors     WHERE instructor_id = 'c1000000-0000-0000-0000-000000000019';
DELETE FROM instructor_universities WHERE instructor_id = 'c1000000-0000-0000-0000-000000000019';
DELETE FROM instructors            WHERE id            = 'c1000000-0000-0000-0000-000000000019';

INSERT INTO course_instructors (course_id, instructor_id)
SELECT c, 'c1000000-0000-0000-0000-000000000020'
FROM (VALUES ('b1000000-0000-0000-0000-000000000016'::uuid),
             ('b1000000-0000-0000-0000-000000000019'::uuid)) v(c)
WHERE NOT EXISTS (SELECT 1 FROM course_instructors ci
                  WHERE ci.course_id = v.c AND ci.instructor_id = 'c1000000-0000-0000-0000-000000000020');

-- ── PART C: prices ──────────────────────────────────────────────────
UPDATE courses SET bundle_price_egp = 700  WHERE id = 'b1000000-0000-0000-0000-000000000016'; -- Math 1
UPDATE courses SET bundle_price_egp = 2000 WHERE id = 'b1000000-0000-0000-0000-000000000017'; -- Sci 1
UPDATE courses SET bundle_price_egp = 2300 WHERE id = 'b1000000-0000-0000-0000-000000000019'; -- Math 2
UPDATE courses SET bundle_price_egp = 2300 WHERE id = 'b1000000-0000-0000-0000-00000000001a'; -- Sci 2
UPDATE courses SET bundle_price_egp = 1200 WHERE id = 'b1000000-0000-0000-0000-000000000018'; -- CS

UPDATE course_items SET price_egp = 400  WHERE id = 'c9ef21f1-f7c9-4260-b9e8-9158b447f29b'; -- Math 1 Test 1
UPDATE course_items SET price_egp = 500  WHERE id = 'dc66fe7d-dcc8-4d93-87d2-f7fbc45f8d63'; -- Math 1 Test 2
UPDATE course_items SET price_egp = 1200 WHERE id = '0f624ed6-1b3a-4ba4-82af-2819530ed63e'; -- Sci 1 Test 1
UPDATE course_items SET price_egp = 1200 WHERE id = 'de0de1c4-59c2-4f3a-a69c-694d23544f6c'; -- Sci 1 Test 2

-- ── PART D: bundles (all four already exist with the right components) ──
UPDATE bundles SET price_egp = 2295, published = true  WHERE id = 'd1000000-0000-0000-0000-00000000000b';
UPDATE bundles SET price_egp = 4640, published = false WHERE id = 'd1000000-0000-0000-0000-00000000000c'; -- 3 components, already linked
UPDATE bundles SET price_egp = 1360, published = true  WHERE id = 'd1000000-0000-0000-0000-00000000000d';
UPDATE bundles SET price_egp = 1445, published = true  WHERE id = 'd1000000-0000-0000-0000-00000000000e';

-- Names per the pricing sheet
UPDATE bundles SET name = 'Eng IFP Semester 1 Bundle: Math 1 + Science 1 (whole modules)'          WHERE id = 'd1000000-0000-0000-0000-00000000000b';
UPDATE bundles SET name = 'Eng IFP Semester 2 Bundle: Math 2 + Science 2 + CS (whole modules)'     WHERE id = 'd1000000-0000-0000-0000-00000000000c';

COMMIT;
