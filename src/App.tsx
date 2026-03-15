/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

import { useEffect } from 'react';
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { Toaster } from 'react-hot-toast';
import { useAuthStore } from './store/authStore';
import { ProtectedRoute } from './components/auth/ProtectedRoute';
import { AppLayout } from './components/layout/AppLayout';
import { LoginPage } from './pages/auth/LoginPage';
import { RegisterPage } from './pages/auth/RegisterPage';
import { DashboardPage } from './pages/dashboard/DashboardPage';
import { KanbanBoard } from './components/kanban/KanbanBoard';
import { QRCodesPage } from './pages/qrcodes/QRCodesPage';
import { ClientsPage } from './pages/clients/ClientsPage';
import { DealsPage } from './pages/deals/DealsPage';
import { CommissionsPage } from './pages/commissions/CommissionsPage';

export default function App() {
  const { initialize } = useAuthStore();

  useEffect(() => {
    initialize();
  }, [initialize]);

  return (
    <BrowserRouter>
      <Toaster position="top-right" />
      <Routes>
        <Route path="/login" element={<LoginPage />} />
        <Route path="/cadastro" element={<RegisterPage />} />
        
        <Route element={<ProtectedRoute><AppLayout /></ProtectedRoute>}>
          <Route path="/" element={<DashboardPage />} />
          <Route path="/clientes" element={<ClientsPage />} />
          <Route path="/negocios" element={<DealsPage />} />
          <Route path="/kanban" element={<KanbanBoard />} />
          <Route path="/comissoes" element={<CommissionsPage />} />
          <Route path="/qrcodes" element={<QRCodesPage />} />
          
          {/* Admin routes */}
          <Route path="/admin/parceiros" element={<ProtectedRoute allowedRoles={['admin']}><div>Parceiros</div></ProtectedRoute>} />
          <Route path="/admin/produtos" element={<ProtectedRoute allowedRoles={['admin']}><div>Produtos</div></ProtectedRoute>} />
        </Route>
        
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </BrowserRouter>
  );
}
