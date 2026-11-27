# Dune SQL: Decode Custom DEX Events from Raw Logs (topic0, Indexed Topics, Data Slots, Maker/Taker)

> **Full write-up:** [Decoding Custom DEX Events with Dune Analytics](https://www.scalolabs.com/blog/web3-analytics/decoding-custom-dex-events-with-dune-analytics)

## What this does

Most order-book DEXs do not emit clean, well-labeled events. Without a working Dune decoder you get a raw log with a `topic0` hash, a few indexed topics and a `data` blob. This repo holds the pattern from the post for decoding those logs by hand with SQL:

| Step | File | What it does |
|---|---|---|
| 1 | [`sql/01_filter_by_topic0.sql`](sql/01_filter_by_topic0.sql) | Anchor the query on the event: `topic0` is the keccak256 of the event signature |
| 2 | [`sql/02_decode_indexed_address.sql`](sql/02_decode_indexed_address.sql) | Indexed params live in `topic1..3` as 32-byte words; slice the last 20 bytes for an address (`bytearray_substring(topic1, 13, 20)`) |
| 3 | [`sql/03_slice_data_slots.sql`](sql/03_slice_data_slots.sql) | Non-indexed params are packed 32 bytes each in `data`; slice sequentially |
| 4 | [`sql/04_maker_taker_union.sql`](sql/04_maker_taker_union.sql) | Credit both sides of a fill with `UNION ALL` so makers are not undercounted |
| - | [`topic0.py`](topic0.py) | Helper to compute `topic0` from an event signature |

The same three-step decode (identify by `topic0`, slice indexed topics, slice `data` sequentially) works for any custom on-chain program: permission registries, staking contracts, bespoke reward systems. The remaining hard case is dynamic-length fields (strings, arrays), which the post leaves for a follow-up.

## Business use case for marketers

If you build trader leaderboards, retention cohorts or volume-based rewards from fill events and only read `topic1`, you will systematically undercount every maker, and nobody notices until the numbers look low against the frontend. Always spot-check a handful of decoded addresses against a block explorer before trusting a table you did not build the decode logic for.

## Setup

These are Dune (Trino) queries. Paste a file into a Dune query and replace the placeholders:

- `xxx.logs`: your chain's raw logs table (for example `ethereum.logs`)
- `0x<dex_contract>`: the DEX contract address
- `0x<order_placed_signature_hash>` / `0x<order_filled_signature_hash>`: the `topic0` hashes (use `topic0.py` or read them from a known transaction's raw logs)

The example events (`OrderPlaced`, `OrderFilled`) are the illustrative ones from the post, not a specific protocol's ABI.

```bash
pip install -r requirements.txt
python topic0.py "OrderPlaced(address,uint256,uint256)"
```

## Required keys

No API keys. A Dune account is needed to run the queries.

## Files and provenance

| File | Source |
|---|---|
| `sql/01_filter_by_topic0.sql` | Verbatim query from the post |
| `sql/02_decode_indexed_address.sql` | `bytearray_substring` line verbatim; surrounding SELECT **reconstructed** to make it runnable |
| `sql/03_slice_data_slots.sql` | Slice lines verbatim; surrounding SELECT and `bytearray_to_uint256` casts **reconstructed** |
| `sql/04_maker_taker_union.sql` | Verbatim query; one fix: the post's second branch lost its table schema (`FROM .logs`), written as `xxx.logs` |
| `topic0.py` | **Reconstructed** helper (the post mentions a web3.py one-liner but gives no code) |

## Author

Built by [Adil Khan](https://www.scalolabs.com) at [Scalo Labs](https://www.scalolabs.com) · [LinkedIn](https://www.linkedin.com/in/madilkhan) · [All write-ups](https://www.scalolabs.com/blog)

Questions or improvements? Open an issue.

## License

MIT. See [LICENSE](LICENSE).
