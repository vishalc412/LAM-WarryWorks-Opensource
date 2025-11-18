/**
 * API Client for backend communication
 */

import axios, { AxiosInstance, AxiosError, InternalAxiosRequestConfig } from 'axios';

const API_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost/api/v1';

// Create axios instance
const apiClient: AxiosInstance = axios.create({
  baseURL: API_URL,
  timeout: 30000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor
apiClient.interceptors.request.use(
  (config: InternalAxiosRequestConfig) => {
    // Add auth token if available
    const token = localStorage.getItem('access_token');
    if (token && config.headers) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error: AxiosError) => {
    return Promise.reject(error);
  }
);

// Response interceptor
apiClient.interceptors.response.use(
  (response) => response,
  async (error: AxiosError) => {
    const originalRequest = error.config as InternalAxiosRequestConfig & { _retry?: boolean };

    // Handle 401 - Unauthorized
    if (error.response?.status === 401 && !originalRequest._retry) {
      originalRequest._retry = true;

      try {
        // Try to refresh token
        const refreshToken = localStorage.getItem('refresh_token');
        if (refreshToken) {
          const response = await axios.post(`${API_URL}/auth/refresh`, {
            refresh_token: refreshToken,
          });

          const { access_token } = response.data;
          localStorage.setItem('access_token', access_token);

          // Retry original request with new token
          if (originalRequest.headers) {
            originalRequest.headers.Authorization = `Bearer ${access_token}`;
          }
          return apiClient(originalRequest);
        }
      } catch (refreshError) {
        // Refresh failed - logout user
        localStorage.removeItem('access_token');
        localStorage.removeItem('refresh_token');
        window.location.href = '/login';
        return Promise.reject(refreshError);
      }
    }

    return Promise.reject(error);
  }
);

export default apiClient;

// API response types
export interface ApiResponse<T = any> {
  success: boolean;
  data?: T;
  message?: string;
  error?: {
    code: string;
    message: string;
    details?: any[];
  };
  timestamp?: string;
}

export interface PaginatedResponse<T> {
  success: boolean;
  data: T[];
  total: number;
  skip: number;
  limit: number;
}

// Authentication API
export const authApi = {
  login: (username: string, password: string) =>
    apiClient.post<ApiResponse>('/auth/login', { username, password }),

  logout: () => apiClient.post<ApiResponse>('/auth/logout'),

  getCurrentUser: () => apiClient.get<ApiResponse>('/auth/me'),

  refreshToken: (refreshToken: string) =>
    apiClient.post<ApiResponse>('/auth/refresh', { refresh_token: refreshToken }),
};

// Customer API
export const customerApi = {
  list: (params?: { skip?: number; limit?: number; search?: string }) =>
    apiClient.get<PaginatedResponse<any>>('/customers', { params }),

  get: (customerId: string) =>
    apiClient.get<ApiResponse>(`/customers/${customerId}`),

  create: (data: any) =>
    apiClient.post<ApiResponse>('/customers', data),

  update: (customerId: string, data: any) =>
    apiClient.put<ApiResponse>(`/customers/${customerId}`, data),

  get360View: (customerId: string) =>
    apiClient.get<ApiResponse>(`/customers/${customerId}/360`),
};

// Loan Application API
export const loanApplicationApi = {
  list: (params?: any) =>
    apiClient.get<PaginatedResponse<any>>('/loan-applications', { params }),

  get: (applicationId: string) =>
    apiClient.get<ApiResponse>(`/loan-applications/${applicationId}`),

  create: (data: any) =>
    apiClient.post<ApiResponse>('/loan-applications', data),

  submit: (applicationId: string) =>
    apiClient.post<ApiResponse>(`/loan-applications/${applicationId}/submit`),

  approve: (applicationId: string, data: any) =>
    apiClient.post<ApiResponse>(`/loan-applications/${applicationId}/approve`, data),

  reject: (applicationId: string, data: any) =>
    apiClient.post<ApiResponse>(`/loan-applications/${applicationId}/reject`, data),
};

// Loan API
export const loanApi = {
  list: (params?: any) =>
    apiClient.get<PaginatedResponse<any>>('/loans', { params }),

  get: (loanId: string) =>
    apiClient.get<ApiResponse>(`/loans/${loanId}`),

  getSchedule: (loanId: string) =>
    apiClient.get<ApiResponse>(`/loans/${loanId}/schedule`),

  disburse: (data: any) =>
    apiClient.post<ApiResponse>('/loans/disburse', data),
};

// Payment API
export const paymentApi = {
  record: (data: any) =>
    apiClient.post<ApiResponse>('/payments', data),

  processOnline: (loanId: string, amount: number) =>
    apiClient.post<ApiResponse>('/payments/online', { loan_id: loanId, amount }),

  get: (paymentId: string) =>
    apiClient.get<ApiResponse>(`/payments/${paymentId}`),
};
