-- Step 3: pull non-indexed params from data.
-- Source: blog post https://www.scalolabs.com/blog/web3-analytics/decoding-custom-dex-events-with-dune-analytics
-- The two bytearray_substring lines are verbatim from the post.
-- RECONSTRUCTED: the surrounding SELECT/FROM/WHERE and the bytearray_to_uint256
-- wrapping (the post says to cast raw bytes to an integer after slicing, and names
-- bytearray_to_uint256) are added here to make the snippet runnable.
--
-- Non-indexed fields are packed in declaration order, 32 bytes per field regardless
-- of the field's real size. For the example event, data = orderId (32 bytes) then
-- amount (32 bytes).
--
-- Offset rule from the post: if an ADDRESS is packed into data (not indexed), it is
-- still a full 32-byte word, so extract it with
--   bytearray_substring(data, <slot_start> + 13, 20)
-- not <slot_start> + 1.

SELECT
  bytearray_substring(data, 1, 32)  AS order_id_raw,
  bytearray_substring(data, 33, 32) AS amount_raw,
  bytearray_to_uint256(bytearray_substring(data, 1, 32))  AS order_id,
  bytearray_to_uint256(bytearray_substring(data, 33, 32)) AS amount
FROM xxx.logs
WHERE contract_address = 0x<dex_contract>
AND topic0 = 0x<order_placed_signature_hash>
