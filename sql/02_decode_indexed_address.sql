-- Step 2: pull indexed params straight from topics.
-- Source: blog post https://www.scalolabs.com/blog/web3-analytics/decoding-custom-dex-events-with-dune-analytics
-- The bytearray_substring line is verbatim from the post.
-- RECONSTRUCTED: the surrounding SELECT/FROM/WHERE is added here only to make the
-- snippet runnable; it reuses the Step 1 filter.
--
-- An indexed address lives in topic1 as a full 32-byte word, left-padded.
-- Addresses are 20 bytes, so slice bytes 13-32: bytearray_substring(binary, start, length)
-- is 1-indexed in Trino, hence start = 13, length = 20.

SELECT
  bytearray_substring(topic1, 13, 20) AS owner_address
FROM xxx.logs
WHERE contract_address = 0x<dex_contract>
AND topic0 = 0x<order_placed_signature_hash>
