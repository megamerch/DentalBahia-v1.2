import React from 'react';
import { useTranslation } from 'react-i18next';
import { MessageCircle } from 'lucide-react';

const WhatsAppWidget = () => {
  const { i18n } = useTranslation();
  const phoneNumber = '+34692248724';
  
  const messages = {
    en: "Hello, please can I book an appointment for:-",
    es: "Hola, ¿puedo reservar una cita para:-",
    fr: "Bonjour, puis-je prendre rendez-vous pour:-",
    de: "Hallo, kann ich bitte einen Termin vereinbaren für:-"
  };

  const handleClick = () => {
    const message = encodeURIComponent(messages[i18n.language as keyof typeof messages] || messages.en);
    window.open(`https://wa.me/${phoneNumber}?text=${message}`, '_blank');
  };

  return (
    <button
      onClick={handleClick}
      className="fixed bottom-8 right-8 z-40 bg-[#25D366] hover:bg-[#20BD5C] text-white px-6 py-2.5 rounded-md shadow-lg transition-transform hover:scale-110 flex items-center space-x-3"
      aria-label="Chat on WhatsApp"
    >
      <MessageCircle size={32} className="flex-shrink-0" />
      <div className="text-center leading-none min-w-[80px] space-y-1">
        <div className="text-[14px] font-medium tracking-wider">WhatsApp</div>
        <div className="text-[13px] font-bold text-[#00A0A0]">Dental Bahia</div>
      </div>
    </button>
  );
};

export default WhatsAppWidget;