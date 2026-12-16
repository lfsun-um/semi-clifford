"""Exact two-qutrit algorithms for Preliminary Ideas, Sections 3–5."""
from itertools import product

from sage.all import (
    CyclotomicField, GF, VectorSpace, block_matrix, diagonal_matrix,
    identity_matrix, matrix, vector, zero_matrix,
)

p, n = 3, 2
d, m = p**n, 2*n
field = GF(p)
V = VectorSpace(field, m)
exact = CyclotomicField(p)
omega = exact.gen()
local_I = identity_matrix(exact, p, sparse=False)
I = identity_matrix(exact, d, sparse=False)
E = identity_matrix(field, m)
J = block_matrix([[zero_matrix(field, n), identity_matrix(field, n)],
                  [-identity_matrix(field, n), zero_matrix(field, n)]])

X = matrix(exact, p, p, lambda i, j: int(i == (j+1) % p), sparse=False)
Z = diagonal_matrix(exact, [omega**j for j in range(p)], sparse=False)
labels = list(product(range(p), repeat=m))


def dagger(A):
    return A.conjugate_transpose()


def weyl(label):
    """X^x Z^(-z) with phase ω^(-x·z/2), for the reference's +J."""
    a = V(label)
    x, z = a[:n], a[n:]
    phase = omega**int(-x.dot_product(z) / field(2))
    return phase * (X**int(x[0]) * Z**(-int(z[0]))).tensor_product(
        X**int(x[1]) * Z**(-int(z[1]))
    )


# Identify a projective Pauli by a normalized matrix signature.
def signature(A):
    entries = A.list()
    pivot = next((value for value in entries if value), None)
    if pivot is None:
        return None, None
    return tuple(value / pivot for value in entries), pivot


paulis = {}
for label in labels:
    key, pivot = signature(weyl(label))
    paulis[key] = (label, pivot)
generators = [weyl(e) for e in V.basis()]
root_exponents = {omega**k: field(k) for k in range(p)}


def pauli_image(A):
    key, pivot = signature(A)
    if key not in paulis:
        return None
    label, canonical_pivot = paulis[key]
    return V(label), pivot / canonical_pivot


def clifford_data(B):
    Bdag = dagger(B)
    if Bdag * B != I:
        return None
    images = [pauli_image(B * W * Bdag) for W in generators]
    if any(image is None for image in images):
        return None
    columns, phases = zip(*images)
    S = matrix(field, columns).transpose()
    assert S.transpose() * J * S == J
    r = vector(field, [root_exponents[phase] for phase in phases])
    q = S * J * r
    assert vector(field, [q.dot_product(J * col) for col in columns]) == r
    return S, q, r


def third_level_data(U):
    """Return generator triples (S_i,q_i,r_i), or None on rejection."""
    Udag = dagger(U)
    if Udag * U != I:
        return None
    data = []
    for W in generators:
        item = clifford_data(U * W * Udag)
        if item is None:
            return None
        data.append(item)
    return data


def examples():
    sites = list(product(range(p), repeat=n))
    cubic = diagonal_matrix(exact, [omega**(x*x*y) for x, y in sites], sparse=False)
    fourier = matrix(exact, p, p, lambda i, j: omega**(i*j), sparse=False)
    clifford = (fourier / (1 + 2*omega)).tensor_product(local_I)
    negative = diagonal_matrix(exact, [-1] + [1]*(d-1), sparse=False)
    transposition = matrix(exact, d, d,
                           lambda i, j: int(i == (1-j if j < 2 else j)), sparse=False)
    return {
        "identity": (I, True),
        "Pauli": (generators[0], True),
        "Clifford Fourier": (clifford, True),
        "cubic x1^2 x2": (cubic, True),
        "Clifford-modified cubic": (clifford * cubic * clifford, True),
        "single-state sign": (negative, False),
        "basis-state transposition": (transposition, False),
    }


def representation(S):
    """Check the hypotheses and return the matrix-valued homomorphism."""
    assert len(S) == m
    assert all(A.transpose() * J * A == J and A**p == E for A in S)
    assert all(A*B == B*A for A, B in product(S, repeat=2))
    powers = [[A**k for k in range(p)] for A in S]

    def evaluate(a):
        result = E
        for table, exponent in zip(powers, a):
            result = result * table[int(exponent)]
        return result

    return evaluate


def exhaustive_kernel(S):
    evaluate = representation(S)
    solutions = [V(a) for a in labels if evaluate(a) == E]
    kernel = V.subspace(solutions)
    assert len(solutions) == p**kernel.dimension()
    return kernel


def triangularize(S):
    """Extend an invariant flag one quotient fixed vector at a time."""
    P = E
    for k in range(m-1):
        transported = [P.inverse() * A * P for A in S]
        equations = matrix(field, [
            list(row)
            for A in transported
            for row in (A-E)[k:, k:].rows()
        ])
        fixed = equations.right_kernel().basis()
        assert fixed
        quotient = VectorSpace(field, m-k)
        extension = [fixed[0]]
        for e in quotient.basis():
            if e not in quotient.subspace(extension):
                extension.append(e)
        change = identity_matrix(field, m)
        change[k:, k:] = matrix(field, extension).transpose()
        P = P * change
    T = [P.inverse() * A * P for A in S]
    assert all(all(A[i,j] == E[i,j] for i in range(m) for j in range(i+1)) for A in T)
    return T


def filtration_kernel(S):
    representation(S)
    T = triangularize(S)
    # T acts in a flag basis, so use identity/order/commutation here;
    # the change of basis need not preserve the original J.
    def evaluate(a):
        result = E
        for A, exponent in zip(T, a):
            result = result * A**int(exponent)
        return result

    subspace = V
    dimensions = [m]
    for offset in range(1, m):
        basis = subspace.basis_matrix()
        columns = []
        for a in subspace.basis():
            A = evaluate(a)
            columns.append([A[i, i+offset] for i in range(m-offset)])
        linear_map = matrix(field, len(columns), m-offset,
                            [entry for col in columns for entry in col]).transpose()
        subspace = V.subspace([v * basis for v in linear_map.right_kernel().basis()])
        dimensions.append(subspace.dimension())
    return subspace, dimensions


def coisotropy(kernel):
    perpendicular = (kernel.basis_matrix() * J).right_kernel()
    return perpendicular, all(v in kernel for v in perpendicular.basis())
