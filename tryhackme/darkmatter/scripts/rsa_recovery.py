#!/usr/bin/env python3
"""Educational recovery of a deliberately weak RSA key in an authorized lab.
No challenge-specific key material is embedded. Not production cryptography.
"""
from math import isqrt, gcd
from time import perf_counter

n = int(input("RSA modulus (n): "))
e = int(input("Public exponent (e): "))

print(f"\n[+] RSA modulus size: {n.bit_length()} bits")
start = perf_counter()
a = isqrt(n)
if a * a < n:
    a += 1

for iteration in range(1, 1_000_001):
    b_squared = a * a - n
    b = isqrt(b_squared)
    if b * b == b_squared:
        p = a - b
        q = a + b
        if p > 1 and p * q == n:
            break
    a += 1
else:
    raise RuntimeError("Factorization limit reached")

print(f"[+] Factor p: {p}")
print(f"[+] Factor q: {q}")
print(f"[+] Factorization verified: {p * q == n}")
print(f"[+] Factor difference: {abs(p - q)}")
print(f"[+] Iterations: {iteration}")

phi = (p - 1) * (q - 1)
assert gcd(e, phi) == 1

d = pow(e, -1, phi)
print(f"[+] Euler totient: {phi}")
print(f"[+] Private exponent (d): {d}")
print(f"[+] Inverse verified: {(e * d) % phi == 1}")

message = 42
ciphertext = pow(message, e, n)
recovered = pow(ciphertext, d, n)
assert recovered == message
print("[+] RSA round-trip validation: PASSED")
print(f"[+] Elapsed time: {perf_counter() - start:.6f} seconds")
