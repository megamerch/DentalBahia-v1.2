import React from 'react';
import Hero from '../components/home/Hero';
import ServicesOverview from '../components/home/ServicesOverview';
import AboutOverview from '../components/home/AboutOverview';
import Testimonials from '../components/home/Testimonials';
import AppointmentForm from '../components/home/AppointmentForm';
import GoogleReviews from '../components/common/GoogleReviews';

const Home = () => {
  return (
    <>
      <Hero />
      <ServicesOverview />
      <AboutOverview />
      <GoogleReviews />
      <Testimonials />
      <AppointmentForm />
    </>
  );
};

export default Home;