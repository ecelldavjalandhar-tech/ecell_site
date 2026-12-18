import React, { createContext, useContext, useState, useEffect } from 'react';
import { api } from '../services/api';
import { API_BASE } from '../services/api';

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let cancelled = false;

    async function verifySession() {
      // Guard against non-browser environments (SSR, preview, tests)
      if (typeof localStorage === 'undefined') {
        if (!cancelled) setLoading(false);
        return;
      }

      try {
        const token = localStorage.getItem('ecell_admin_token');
        const storedUser = api.getStoredUser();

        if (!token || !storedUser) {
          if (!cancelled) {
            setUser(null);
            setLoading(false);
          }
          return;
        }

        // Verify token is still valid with the server
        try {
          const res = await fetch(`${API_BASE}/auth/check.php`, {
            headers: {
              'Content-Type': 'application/json',
              'Authorization': `Bearer ${token}`
            }
          });

          // If the response is not JSON (e.g. HTML error page from misconfigured server), handle gracefully
          let data = null;
          const contentType = res.headers.get('content-type');
          if (contentType && contentType.includes('application/json')) {
            data = await res.json();
          }

          if (!cancelled) {
            if (data && data.success && data.data?.user) {
              localStorage.setItem('ecell_admin_user', JSON.stringify(data.data.user));
              setUser(data.data.user);
            } else {
              api.logout();
              setUser(null);
            }
            setLoading(false);
          }
        } catch {
          // Backend unreachable — clear stale session but allow app to render
          if (!cancelled) {
            api.logout();
            setUser(null);
            setLoading(false);
          }
        }
      } catch {
        // Any unexpected error must not hang the loading state
        if (!cancelled) {
          setUser(null);
          setLoading(false);
        }
      }
    }

    verifySession();

    return () => {
      cancelled = true;
    };
  }, []);

  const login = async (username, password) => {
    const res = await api.login(username, password);
    if (res.success && res.data) {
      setUser(res.data.user);
    }
    return res;
  };

  const logout = () => {
    api.logout();
    setUser(null);
  };

  return (
    <AuthContext.Provider value={{ user, isAuthenticated: !!user, login, logout, loading }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
}
