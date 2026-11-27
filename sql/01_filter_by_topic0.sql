-- Step 1: identify the event by topic0.
-- Source: blog post https://www.scalolabs.com/blog/web3-analytics/decoding-custom-dex-events-with-dune-analytics
-- Query body is the post's snippet (verbatim). Comments added.
--
-- topic0 = keccak256("OrderPlaced(address,uint256,uint256)") for the post's example event:
--   event OrderPlaced(address indexed owner, uint256 orderId, uint256 amount);
-- Replace `xxx` with the chain schema (for example `ethereum`) and fill in the placeholders.

SELECT *
FROM xxx.logs
WHERE contract_address = 0x<dex_contract>
AND topic0 = 0x<order_placed_signature_hash>
