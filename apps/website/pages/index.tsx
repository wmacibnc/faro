export default function Home() {
  return (
    <main style={{ 
      minHeight: '100vh', 
      display: 'flex', 
      flexDirection: 'column',
      alignItems: 'center',
      justifyContent: 'center',
      padding: '20px',
      fontFamily: 'system-ui, sans-serif',
      backgroundColor: '#f8fafc'
    }}>
      <div style={{ textAlign: 'center' }}>
        <div style={{ fontSize: '4rem', marginBottom: '1rem' }}>❤️</div>
        <h1 style={{ 
          fontSize: '3.5rem', 
          fontWeight: 'bold',
          color: '#0f172a',
          marginBottom: '1rem'
        }}>
          FARO
        </h1>
        <p style={{ 
          fontSize: '1.5rem', 
          color: '#475569',
          marginBottom: '2rem',
          maxWidth: '600px'
        }}>
          Quem você ama, por perto.
        </p>
        <p style={{ 
          fontSize: '1.1rem', 
          color: '#64748b',
          marginBottom: '2rem',
          maxWidth: '500px',
          lineHeight: '1.6'
        }}>
          Faro ajuda famílias a cuidar umas das outras, acompanhar seus pets e agir rapidamente quando necessário.
        </p>
        <button style={{
          padding: '16px 48px',
          fontSize: '1.1rem',
          fontWeight: '600',
          backgroundColor: '#0F172A',
          color: 'white',
          border: 'none',
          borderRadius: '16px',
          cursor: 'pointer',
          minHeight: '56px',
          transition: 'transform 0.2s'
        }}
        onMouseEnter={(e) => e.currentTarget.style.transform = 'scale(1.05)'}
        onMouseLeave={(e) => e.currentTarget.style.transform = 'scale(1)'}
        >
          Baixar aplicativo
        </button>
      </div>
    </main>
  );
}