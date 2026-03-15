import { Outlet, Link, useLocation } from 'react-router-dom';
import { useAuthStore } from '../../store/authStore';
import { 
  LayoutDashboard, 
  Users, 
  Briefcase, 
  KanbanSquare, 
  DollarSign, 
  QrCode, 
  LogOut,
  Menu,
  X,
  Bell
} from 'lucide-react';
import { useState } from 'react';

export function AppLayout() {
  const { profile, signOut } = useAuthStore();
  const location = useLocation();
  const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false);

  const navigation = [
    { name: 'Dashboard', href: '/', icon: LayoutDashboard },
    { name: 'Meus Clientes', href: '/clientes', icon: Users },
    { name: 'Negócios', href: '/negocios', icon: Briefcase },
    { name: 'Kanban', href: '/kanban', icon: KanbanSquare },
    { name: 'Comissões', href: '/comissoes', icon: DollarSign },
    { name: 'Meus QR Codes', href: '/qrcodes', icon: QrCode },
  ];

  if (profile?.role === 'admin') {
    navigation.push(
      { name: 'Todos Parceiros', href: '/admin/parceiros', icon: Users },
      { name: 'Produtos', href: '/admin/produtos', icon: Briefcase }
    );
  }

  return (
    <div className="min-h-screen bg-gray-50 flex">
      {/* Sidebar for desktop */}
      <div className="hidden md:flex md:w-64 md:flex-col md:fixed md:inset-y-0 bg-indigo-900">
        <div className="flex-1 flex flex-col min-h-0">
          <div className="flex items-center h-16 flex-shrink-0 px-4 bg-indigo-950">
            <h1 className="text-xl font-bold text-white tracking-tight">ParceirosApp</h1>
          </div>
          <div className="flex-1 flex flex-col overflow-y-auto">
            <nav className="flex-1 px-2 py-4 space-y-1">
              {navigation.map((item) => {
                const isActive = location.pathname === item.href;
                return (
                  <Link
                    key={item.name}
                    to={item.href}
                    className={`group flex items-center px-2 py-2 text-sm font-medium rounded-md ${
                      isActive
                        ? 'bg-indigo-800 text-white'
                        : 'text-indigo-100 hover:bg-indigo-700 hover:text-white'
                    }`}
                  >
                    <item.icon
                      className={`mr-3 flex-shrink-0 h-5 w-5 ${
                        isActive ? 'text-white' : 'text-indigo-300 group-hover:text-white'
                      }`}
                      aria-hidden="true"
                    />
                    {item.name}
                  </Link>
                );
              })}
            </nav>
          </div>
          <div className="flex-shrink-0 flex border-t border-indigo-800 p-4">
            <div className="flex-shrink-0 w-full group block">
              <div className="flex items-center">
                <div>
                  <div className="inline-block h-9 w-9 rounded-full bg-indigo-500 flex items-center justify-center text-white font-bold">
                    {profile?.full_name?.charAt(0) || 'U'}
                  </div>
                </div>
                <div className="ml-3">
                  <p className="text-sm font-medium text-white">{profile?.full_name}</p>
                  <p className="text-xs font-medium text-indigo-200 group-hover:text-white">
                    Ver perfil
                  </p>
                </div>
                <button 
                  onClick={() => signOut()}
                  className="ml-auto text-indigo-200 hover:text-white"
                >
                  <LogOut className="h-5 w-5" />
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Mobile menu */}
      <div className="md:hidden">
        {/* Mobile header */}
        <div className="fixed top-0 left-0 right-0 z-10 bg-indigo-900 flex items-center justify-between h-16 px-4">
          <h1 className="text-xl font-bold text-white">ParceirosApp</h1>
          <button
            onClick={() => setIsMobileMenuOpen(!isMobileMenuOpen)}
            className="text-indigo-100 hover:text-white focus:outline-none"
          >
            {isMobileMenuOpen ? <X className="h-6 w-6" /> : <Menu className="h-6 w-6" />}
          </button>
        </div>

        {/* Mobile nav */}
        {isMobileMenuOpen && (
          <div className="fixed inset-0 z-20 bg-indigo-900 pt-16">
            <nav className="px-2 py-4 space-y-1">
              {navigation.map((item) => {
                const isActive = location.pathname === item.href;
                return (
                  <Link
                    key={item.name}
                    to={item.href}
                    onClick={() => setIsMobileMenuOpen(false)}
                    className={`group flex items-center px-2 py-3 text-base font-medium rounded-md ${
                      isActive
                        ? 'bg-indigo-800 text-white'
                        : 'text-indigo-100 hover:bg-indigo-700 hover:text-white'
                    }`}
                  >
                    <item.icon className="mr-4 flex-shrink-0 h-6 w-6" />
                    {item.name}
                  </Link>
                );
              })}
              <button
                onClick={() => {
                  signOut();
                  setIsMobileMenuOpen(false);
                }}
                className="w-full group flex items-center px-2 py-3 text-base font-medium rounded-md text-indigo-100 hover:bg-indigo-700 hover:text-white"
              >
                <LogOut className="mr-4 flex-shrink-0 h-6 w-6" />
                Sair
              </button>
            </nav>
          </div>
        )}
      </div>

      {/* Main content */}
      <div className="md:pl-64 flex flex-col flex-1 w-full">
        <main className="flex-1 pt-16 md:pt-0">
          <div className="py-6">
            <div className="max-w-7xl mx-auto px-4 sm:px-6 md:px-8">
              <Outlet />
            </div>
          </div>
        </main>
      </div>
    </div>
  );
}
