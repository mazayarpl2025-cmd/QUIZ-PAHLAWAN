import { initializeApp, getApps } from 'https://www.gstatic.com/firebasejs/10.12.0/firebase-app.js';

// Supabase configuration
export const SUPABASE_CONFIG = {
  url: 'https://mttyclfloccfcesxtzxt.supabase.co',
  anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im10dHljbGZsb2NjZmNlc3h0enh0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk4ODIwMjksImV4cCI6MjA5NTQ1ODAyOX0.chRKDBH6zhMSQJoS_6t944mXP8GPv7v0NPPXBm_6XQE',
};

// Admin emails
export const ADMIN_EMAILS = [
  'mazayaannabidah@gmail.com',
  'mazayarpl2025@gmail.com',
];

// Firebase configuration
const firebaseConfig = {
  apiKey: "AIzaSyDfT6lELIKRXzh7JQD3FZLXlz28HdOv-Ek",
  authDomain: "pas-x-7f799.firebaseapp.com",
  projectId: "pas-x-7f799",
  storageBucket: "pas-x-7f799.firebasestorage.app",
  messagingSenderId: "470267358214",
  appId: "1:470267358214:web:86428d776fb7aeb778a787",
  measurementId: "G-KBV07WTMCV"
};

// Initialize Firebase (only once)
export const firebaseApp = getApps().length === 0
  ? initializeApp(firebaseConfig)
  : getApps()[0];
