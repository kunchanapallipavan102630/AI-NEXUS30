from django.urls import include, path
from rest_framework.routers import DefaultRouter
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
from .views import *
router=DefaultRouter(); router.register('machines',MachineViewSet,basename='machine')
urlpatterns=[path('auth/register/',RegisterView.as_view()),path('auth/login/',TokenObtainPairView.as_view()),path('auth/refresh/',TokenRefreshView.as_view()),path('dashboard/',DashboardView.as_view()),path('profile/',ProfileView.as_view()),path('notifications/',NotificationListView.as_view()),path('reports/',ReportListView.as_view()),path('warehouse/',WarehouseListView.as_view()),path('energy/',EnergyListView.as_view()),path('predictions/',PredictionListView.as_view()),path('analytics/',AnalyticsView.as_view()),path('settings/',SettingsView.as_view()),path('',include(router.urls))]
