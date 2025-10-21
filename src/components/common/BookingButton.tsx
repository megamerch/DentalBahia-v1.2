import React from 'react';
import { Calendar } from 'lucide-react';
import { useTranslation } from 'react-i18next';

const BookingButton = () => {
  const { t } = useTranslation();

  return (
    <div className="fixed bottom-8 right-8 z-40 hidden">
      <a
        href="#appointment"
        className="btn btn-primary shadow-lg flex items-center space-x-2 animate-bounce"
        style={{ animationDuration: '2s', animationIterationCount: 3 }}
      >
        <Calendar size={20} />
        <span>{t('nav.book')}</span>
      </a>
    </div>
  );
};

export default BookingButton;