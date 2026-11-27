-- Step 4: credit multiple parties from one event (taker AND maker).
-- Source: blog post https://www.scalolabs.com/blog/web3-analytics/decoding-custom-dex-events-with-dune-analytics
-- Query is the post's snippet (verbatim) with one fix: the post's second branch reads
-- "FROM .logs" (the table schema was lost in the page rendering), so it is written
-- here as "xxx.logs" to match the first branch.
--
-- Event used in the post:
--   event OrderFilled(address indexed taker, address indexed maker, uint256 amount, uint256 price);
-- Both addresses are indexed (topic1 = taker, topic2 = maker), so no data slicing is
-- needed for them, but a per-user activity table needs TWO rows per log.
-- If you only pull topic1 you will systematically undercount every maker.

SELECT
  bytearray_substring(topic1, 13, 20) AS user_address,
  'taker' AS role,
  bytearray_substring(data, 1, 32) AS amount_raw
FROM xxx.logs
WHERE topic0 = 0x<order_filled_signature_hash>
UNION ALL
SELECT
  bytearray_substring(topic2, 13, 20) AS user_address,
  'maker' AS role,
  bytearray_substring(data, 1, 32) AS amount_raw
FROM xxx.logs
WHERE topic0 = 0x<order_filled_signature_hash>
