"""
RECONSTRUCTED helper (not in the blog post as code).

The post says you can compute topic0 yourself, and that web3.py has a one-liner
for it. This is that idea written out: topic0 = keccak256 of the canonical event
signature (types only, no names, no spaces).

Requires: pip install web3
Usage:    python topic0.py "OrderPlaced(address,uint256,uint256)"
"""

import sys
from web3 import Web3

signature = sys.argv[1] if len(sys.argv) > 1 else "OrderPlaced(address,uint256,uint256)"
print(Web3.keccak(text=signature).hex())
