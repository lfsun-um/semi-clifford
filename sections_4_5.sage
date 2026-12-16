# MATH 440: Sections 4 and 5, exact arithmetic, p=3, n=2.
# Run with: sage sections_4_5.sage
# Convention: Z|j> = omega^(-j)|j>, W(x,z)=omega^(-x.z/2) X^x Z^z.
# This makes W(a)W(b)=omega^([a,b]/2)W(a+b), [a,b]=x.z'-z.x'.
from itertools import product

p, n = 3, 2
d = p**n
F = GF(p)
K = CyclotomicField(p)
omega = K.gen()
I3 = identity_matrix(K, p, sparse=False)
Ibig = identity_matrix(K, d, sparse=False)
X = matrix(K, p, p, lambda i,j: 1 if i == (j+1)%p else 0)
Z = diagonal_matrix(K, [omega**(-j) for j in range(p)], sparse=False)
inv2 = inverse_mod(2,p)

labels = list(product(range(p), repeat=2*n))
def tensor_all(mats):
    out = matrix(K, 1, 1, [1])
    for M in mats:
        out = out.tensor_product(M)
    return out

def W(a):
    x, z = a[:n], a[n:]
    phase = -sum(x[k]*z[k] for k in range(n))*inv2
    return omega**(ZZ(phase)%p)*tensor_all([X**x[k]*Z**z[k] for k in range(n)])

basis_labels = [tuple(1 if k==j else 0 for k in range(2*n)) for j in range(2*n)]
generators = [W(e) for e in basis_labels]
pauli_matrices = [(a,W(a)) for a in labels]

def dagger(A): return A.conjugate_transpose()
def unitary(A): return dagger(A)*A == Ibig

def identify_pauli(A):
    # Return (label, scalar) when A = scalar * W(label); otherwise None.
    for a,P in pauli_matrices:
        phase = (dagger(P)*A).trace()/d
        if phase != 0 and A == phase*P:
            return (a,phase)
    return None

def is_clifford(B):
    return unitary(B) and all(identify_pauli(B*P*dagger(B)) is not None for P in generators)

def is_C3(U):
    return unitary(U) and all(is_clifford(U*P*dagger(U)) for P in generators)

J = block_matrix(F, [[zero_matrix(F,n), identity_matrix(F,n)],[-identity_matrix(F,n),zero_matrix(F,n)]])

def phase_exponent(lam):
    for r in range(p):
        if lam == omega**r:
            return F(r)
    raise ValueError('Conjugation phase is not a p-th root of unity')

def extract_S_q(B):
    if not is_clifford(B):
        raise ValueError('B is not Clifford')
    cols, r = [], []
    for P in generators:
        outcome = identify_pauli(B*P*dagger(B))
        a,lam = outcome
        cols.append(vector(F,a))
        r.append(phase_exponent(lam))
    S = matrix(F, 2*n, 2*n, lambda i,j: cols[j][i])
    assert S.transpose()*J*S == J
    q = S*J*vector(F,r)
    return S,q,vector(F,r)

def extract_all(U):
    if not is_C3(U):
        raise ValueError('Input gate is not in C3')
    return [extract_S_q(U*P*dagger(U)) for P in generators]

def kernel_exhaustive(S_list):
    I = identity_matrix(F,2*n)
    vectors = []
    for a in labels:
        M = I
        for i in range(2*n):
            M *= S_list[i]**a[i]
        if M == I:
            vectors.append(vector(F,a))
    return vectors

def coisotropy_test(kernel_vectors):
    V = VectorSpace(F,2*n)
    Ksub = V.subspace(kernel_vectors)
    basis = Ksub.basis()
    M = matrix(F,2*n,len(basis), lambda i,j: basis[j][i])
    Kperp = V.subspace((M.transpose()*J).right_kernel().basis())
    return Ksub, Kperp, Kperp.is_subspace(Ksub)

# Section 2 cubic example: f(x1,x2)=x1^2*x2
D = diagonal_matrix(K, [omega**((a*a*b)%p) for a,b in product(range(p),repeat=n)], sparse=False)
CSUM = zero_matrix(K,d,d,sparse=False)
for a,b in product(range(p),repeat=n):
    CSUM[a*p+(a+b)%p,a*p+b] = 1

for name,U in [('identity',Ibig),('cubic D',D),('CSUM times D',CSUM*D)]:
    print('\n===',name,'===')
    print('C3:',is_C3(U),'Clifford:',is_clifford(U))
    data = extract_all(U)
    S_list = [x[0] for x in data]
    for i,(S,q,r) in enumerate(data,1):
        print('generator',i,'S=',list(S.rows()),'q=',list(q),'r=',list(r))
    # Corollary 4.8 checks
    assert all(S**p == identity_matrix(F,2*n) for S in S_list)
    assert all(S*T == T*S for S in S_list for T in S_list)
    kv = kernel_exhaustive(S_list)
    Ksub,Kperp,semi = coisotropy_test(kv)
    print('kernel elements:',len(kv),'dimension:',Ksub.dimension())
    print('orthogonal dimension:',Kperp.dimension(),'coisotropic:',semi)
    assert semi  # these three are semi-Clifford by construction
print('\nAll reference checks passed.')
