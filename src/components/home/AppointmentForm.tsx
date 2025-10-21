import React, { useState, FormEvent, useMemo, useEffect } from 'react';
import { useTranslation } from 'react-i18next';
import { Calendar, Clock, User, Mail, Phone, MessageSquare, CheckCircle, CreditCard } from 'lucide-react';
import emailjs from '@emailjs/browser';
import PhoneInput from 'react-phone-number-input';
import 'react-phone-number-input/style.css';

interface FormData {
  name: string;
  email: string;
  phone: string;
  date: string;
  time: string;
  service: string;
  message: string;
  existingPatient: string;
  dateOfBirth: string;
  idNumber: string;
  idType: string;
}

const EMAILJS_PUBLIC_KEY = 'c1AybQ3dKFvvBQkcH';
const EMAILJS_CLIENT_TEMPLATE = 'CLIENT_TEMPLATE';
const EMAILJS_CLINIC_TEMPLATE = 'CLINIC_TEMPLATE';

const AppointmentForm = () => {
  const { t } = useTranslation();
  const [formData, setFormData] = useState<FormData>({
    name: '',
    email: '',
    phone: '',
    date: '',
    time: '',
    service: '',
    message: '',
    existingPatient: '',
    dateOfBirth: '',
    idNumber: '',
    idType: 'NIE'
  });
  
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [submitStatus, setSubmitStatus] = useState<{
    success: boolean;
    message: string;
  } | null>(null);

  // Initialize EmailJS
  useEffect(() => {
    emailjs.init(EMAILJS_PUBLIC_KEY);
  }, []);
  
  const timeSlots = useMemo(() => {
    const slots: string[] = [];
    
    // Morning slots (9:00 AM - 2:00 PM)
    for (let hour = 9; hour < 14; hour++) {
      for (let minute = 0; minute < 60; minute += 30) {
        const time = `${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}`;
        slots.push(time);
      }
    }
    
    // Afternoon slots (4:00 PM - 8:00 PM)
    for (let hour = 16; hour < 20; hour++) {
      for (let minute = 0; minute < 60; minute += 30) {
        const time = `${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}`;
        slots.push(time);
      }
    }
    
    return slots;
  }, []);

  const isWeekend = (dateString: string): boolean => {
    const date = new Date(dateString);
    const day = date.getDay();
    return day === 0 || day === 6;
  };
  
  const handleChange = (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement | HTMLTextAreaElement>) => {
    const { name, value } = e.target;

    if (name === 'date' && isWeekend(value)) {
      return;
    }

    setFormData((prev) => ({
      ...prev,
      [name]: value,
    }));
  };

  const handlePhoneChange = (value: string) => {
    setFormData((prev) => ({
      ...prev,
      phone: value || '',
    }));
  };
  
  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setIsSubmitting(true);
    
    try {
      // Send email to client
      await emailjs.send(
        'default_service',
        EMAILJS_CLIENT_TEMPLATE,
        {
          to_name: formData.name,
          to_email: formData.email,
          appointment_date: formData.date,
          appointment_time: formData.time,
          service: formData.service
        },
        EMAILJS_PUBLIC_KEY
      );

      // Send email to clinic
      await emailjs.send(
        'default_service',
        EMAILJS_CLINIC_TEMPLATE,
        {
          from_name: formData.name,
          from_email: formData.email,
          phone: formData.phone,
          date: formData.date,
          time: formData.time,
          service: formData.service,
          message: formData.message,
          existing_patient: formData.existingPatient,
          date_of_birth: formData.dateOfBirth,
          id_type: formData.idType,
          id_number: formData.idNumber
        },
        EMAILJS_PUBLIC_KEY
      );
      
      setSubmitStatus({
        success: true,
        message: t('appointment.form.success'),
      });
      
      setFormData({
        name: '',
        email: '',
        phone: '',
        date: '',
        time: '',
        service: '',
        message: '',
        existingPatient: '',
        dateOfBirth: '',
        idNumber: '',
        idType: 'NIE'
      });
    } catch (error) {
      console.error('EmailJS error:', error);
      setSubmitStatus({
        success: false,
        message: t('appointment.form.error'),
      });
    } finally {
      setIsSubmitting(false);
    }
  };
  
  return (
    <section id="appointment" className="section bg-primary-50">
      <div className="container">
        <div className="text-center mb-12">
          <h2 className="section-title">{t('appointment.title')}</h2>
          <p className="max-w-3xl mx-auto text-lg text-gray-600">
            {t('appointment.subtitle')}
          </p>
        </div>
        
        <div className="max-w-3xl mx-auto">
          {submitStatus?.success ? (
            <div className="bg-green-50 border border-green-200 rounded-lg p-6 text-center animate-fade-in">
              <CheckCircle size={48} className="mx-auto text-green-500 mb-4" />
              <h3 className="text-2xl font-bold text-green-700 mb-2">Thank You!</h3>
              <p className="text-green-600">{submitStatus.message}</p>
              <button
                onClick={() => setSubmitStatus(null)}
                className="mt-6 btn btn-primary"
              >
                Book Another Appointment
              </button>
            </div>
          ) : (
            <form onSubmit={handleSubmit} className="bg-white shadow-lg rounded-lg p-8">
              {submitStatus?.success === false && (
                <div className="bg-red-50 border border-red-200 rounded-lg p-4 mb-6 text-red-600">
                  {submitStatus.message}
                </div>
              )}
              
              <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
                <div>
                  <label htmlFor="name" className="form-label">
                    <span className="flex items-center">
                      <User size={16} className="mr-2" />
                      {t('appointment.form.name')}
                    </span>
                  </label>
                  <input
                    type="text"
                    id="name"
                    name="name"
                    value={formData.name}
                    onChange={handleChange}
                    className="form-input bg-primary-50 focus:bg-white transition-colors duration-200"
                    required
                  />
                </div>
                
                <div>
                  <label htmlFor="email" className="form-label">
                    <span className="flex items-center">
                      <Mail size={16} className="mr-2" />
                      {t('appointment.form.email')}
                    </span>
                  </label>
                  <input
                    type="email"
                    id="email"
                    name="email"
                    value={formData.email}
                    onChange={handleChange}
                    className="form-input bg-primary-50 focus:bg-white transition-colors duration-200"
                    required
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
                <div>
                  <label htmlFor="existingPatient" className="form-label">
                    Are you an existing patient?
                  </label>
                  <select
                    id="existingPatient"
                    name="existingPatient"
                    value={formData.existingPatient}
                    onChange={handleChange}
                    className="form-input bg-primary-50 focus:bg-white transition-colors duration-200"
                    required
                  >
                    <option value="">Please select</option>
                    <option value="yes">Yes</option>
                    <option value="no">No</option>
                  </select>
                </div>

                <div>
                  <label htmlFor="dateOfBirth" className="form-label">
                    <span className="flex items-center">
                      <Calendar size={16} className="mr-2" />
                      Date of Birth
                    </span>
                  </label>
                  <input
                    type="date"
                    id="dateOfBirth"
                    name="dateOfBirth"
                    value={formData.dateOfBirth}
                    onChange={handleChange}
                    className="form-input bg-primary-50 focus:bg-white transition-colors duration-200"
                    required
                    max={new Date().toISOString().split('T')[0]}
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
                <div>
                  <label htmlFor="idType" className="form-label">
                    <span className="flex items-center">
                      <CreditCard size={16} className="mr-2" />
                      ID Type
                    </span>
                  </label>
                  <select
                    id="idType"
                    name="idType"
                    value={formData.idType}
                    onChange={handleChange}
                    className="form-input bg-primary-50 focus:bg-white transition-colors duration-200"
                    required
                  >
                    <option value="NIE">NIE</option>
                    <option value="Passport">Passport</option>
                  </select>
                </div>

                <div>
                  <label htmlFor="idNumber" className="form-label">
                    <span className="flex items-center">
                      <CreditCard size={16} className="mr-2" />
                      ID Number
                    </span>
                  </label>
                  <input
                    type="text"
                    id="idNumber"
                    name="idNumber"
                    value={formData.idNumber}
                    onChange={handleChange}
                    className="form-input bg-primary-50 focus:bg-white transition-colors duration-200"
                    required
                  />
                </div>
              </div>
              
              <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
                <div>
                  <label htmlFor="phone" className="form-label">
                    <span className="flex items-center">
                      <Phone size={16} className="mr-2" />
                      {t('appointment.form.phone')}
                    </span>
                  </label>
                  <PhoneInput
                    international
                    defaultCountry="ES"
                    value={formData.phone}
                    onChange={handlePhoneChange}
                    required
                  />
                </div>
                
                <div>
                  <label htmlFor="service" className="form-label">
                    {t('appointment.form.service')}
                  </label>
                  <select
                    id="service"
                    name="service"
                    value={formData.service}
                    onChange={handleChange}
                    className="form-input bg-primary-50 focus:bg-white transition-colors duration-200"
                    required
                  >
                    <option value="">Select a service</option>
                    <option value="implants">{t('services.implants.title')}</option>
                    <option value="braces">{t('services.braces.title')}</option>
                    <option value="aesthetic">{t('services.aesthetic.title')}</option>
                    <option value="restoration">{t('services.restoration.title')}</option>
                    <option value="cleaning">{t('services.cleaning.title')}</option>
                    <option value="emergency">{t('services.emergency.title')}</option>
                  </select>
                </div>
              </div>
              
              <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
                <div>
                  <label htmlFor="date" className="form-label">
                    <span className="flex items-center">
                      <Calendar size={16} className="mr-2" />
                      {t('appointment.form.date')}
                    </span>
                  </label>
                  <input
                    type="date"
                    id="date"
                    name="date"
                    value={formData.date}
                    onChange={handleChange}
                    className="form-input bg-primary-50 focus:bg-white transition-colors duration-200"
                    required
                    min={new Date().toISOString().split('T')[0]}
                    onKeyDown={(e) => e.preventDefault()}
                  />
                  <p className="mt-1 text-sm text-red-500">
                    Note: Weekend appointments are not available
                  </p>
                </div>
                
                <div>
                  <label htmlFor="time" className="form-label">
                    <span className="flex items-center">
                      <Clock size={16} className="mr-2" />
                      {t('appointment.form.time')}
                    </span>
                  </label>
                  <select
                    id="time"
                    name="time"
                    value={formData.time}
                    onChange={handleChange}
                    className="form-input bg-primary-50 focus:bg-white transition-colors duration-200"
                    required
                  >
                    <option value="">Select a time</option>
                    {timeSlots.map((time) => (
                      <option key={time} value={time}>
                        {time}
                      </option>
                    ))}
                  </select>
                </div>
              </div>
              
              <div className="mb-6">
                <label htmlFor="message" className="form-label">
                  <span className="flex items-center">
                    <MessageSquare size={16} className="mr-2" />
                    {t('appointment.form.message')}
                  </span>
                </label>
                <textarea
                  id="message"
                  name="message"
                  value={formData.message}
                  onChange={handleChange}
                  rows={4}
                  className="form-input bg-primary-50 focus:bg-white transition-colors duration-200"
                ></textarea>
              </div>
              
              <button
                type="submit"
                className="btn btn-primary w-full"
                disabled={isSubmitting}
              >
                {isSubmitting ? 'Submitting...' : t('appointment.form.submit')}
              </button>
            </form>
          )}
        </div>
      </div>
    </section>
  );
};

export default AppointmentForm;