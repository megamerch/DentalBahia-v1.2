import React from 'react';
import { Routes, Route } from 'react-router-dom';
import Header from './components/layout/Header';
import Footer from './components/layout/Footer';
import ScrollToTop from './components/common/ScrollToTop';
import Home from './pages/Home';
import Services from './pages/Services';
import Contact from './pages/Contact';
import About from './pages/About';
import Dashboard from './pages/admin/Dashboard';
import DoctorDashboard from './pages/doctor/DoctorDashboard';
import ProtectedRoute from './components/admin/ProtectedRoute';
import ProtectedDoctorRoute from './components/admin/ProtectedDoctorRoute';
import BookingButton from './components/common/BookingButton';
import WhatsAppWidget from './components/common/WhatsAppWidget';

function App() {
  return (
    <Routes>
      <Route path="/admin" element={
        <ProtectedRoute>
          <Dashboard />
        </ProtectedRoute>
      } />
      <Route path="/doctor-admin" element={
        <ProtectedDoctorRoute>
          <DoctorDashboard />
        </ProtectedDoctorRoute>
      } />
      <Route path="*" element={
        <div className="flex flex-col min-h-screen">
          <ScrollToTop />
          <Header />
          <main className="flex-grow">
            <Routes>
              <Route path="/" element={<Home />} />
              <Route path="/services" element={<Services />} />
              <Route path="/about" element={<About />} />
              <Route path="/contact" element={<Contact />} />
            </Routes>
          </main>
          <BookingButton />
          <WhatsAppWidget />
          <Footer />
        </div>
      } />
    </Routes>
  );
}

export default App;