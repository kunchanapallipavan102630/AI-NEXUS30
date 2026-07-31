from django.contrib.auth.models import User
from django.db.models import Avg, Count, Sum
from rest_framework import generics, status, viewsets
from rest_framework.decorators import action
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView
from .models import *
from .serializers import *

class RegisterView(generics.CreateAPIView):
    serializer_class=RegisterSerializer; permission_classes=[AllowAny]
class ProfileView(APIView):
    def get(self,request):
        profile,_=Profile.objects.get_or_create(user=request.user)
        return Response(ProfileSerializer(profile).data)
    def put(self,request):
        profile,_=Profile.objects.get_or_create(user=request.user)
        serializer=ProfileSerializer(profile,data=request.data,partial=True); serializer.is_valid(raise_exception=True); serializer.save()
        return Response(serializer.data)
class DashboardView(APIView):
    def get(self,request):
        machines=request.user.machines
        energy=request.user.energy_readings.aggregate(saved=Sum('saved_kwh'), efficiency=Avg('efficiency'))
        return Response({'username':request.user.username,'email':request.user.email,'machines_online':machines.filter(status='Online').count(),'ai_requests':Prediction.objects.filter(machine__owner=request.user).count(),'energy_saved':str(energy['saved'] or 0),'efficiency':str(round(energy['efficiency'] or 0, 2)),'alerts':NotificationSerializer(request.user.notifications.filter(is_read=False).order_by('-created_at')[:5],many=True).data})
class OwnerViewSet(viewsets.ModelViewSet):
    def get_queryset(self): return self.queryset.filter(owner=self.request.user)
    def perform_create(self,serializer): serializer.save(owner=self.request.user)
class MachineViewSet(OwnerViewSet):
    queryset=Machine.objects.all(); serializer_class=MachineSerializer; filterset_fields=['status','prediction']; search_fields=['name','vibration']; ordering_fields=['name','temperature','power','confidence','created_at']
class NotificationListView(generics.ListAPIView):
    serializer_class=NotificationSerializer; filterset_fields=['severity','is_read']; ordering_fields=['created_at']
    def get_queryset(self): return self.request.user.notifications.all().order_by('-created_at')
class ReportListView(generics.ListAPIView):
    serializer_class=ReportSerializer; filterset_fields=['status','report_type']; search_fields=['name']; ordering_fields=['created_at','name']
    def get_queryset(self): return self.request.user.reports.all().order_by('-created_at')
class WarehouseListView(generics.ListAPIView):
    serializer_class=WarehouseSerializer; search_fields=['sku','name']; ordering_fields=['quantity','updated_at']
    def get_queryset(self): return self.request.user.warehouse_items.all()
class EnergyListView(generics.ListAPIView):
    serializer_class=EnergySerializer; ordering_fields=['created_at','consumed_kwh','efficiency']
    def get_queryset(self): return self.request.user.energy_readings.all().order_by('-created_at')
class PredictionListView(generics.ListAPIView):
    serializer_class=PredictionSerializer; filterset_fields=['prediction','machine']; ordering_fields=['created_at','confidence']
    def get_queryset(self): return Prediction.objects.filter(machine__owner=self.request.user).select_related('machine').order_by('-created_at')
class AnalyticsView(APIView):
    def get(self,request):
        machines=request.user.machines
        return Response({'machine_statuses':list(machines.values('status').annotate(count=Count('id'))),'average_temperature':machines.aggregate(value=Avg('temperature'))['value'] or 0,'energy':EnergySerializer(request.user.energy_readings.order_by('-created_at')[:30],many=True).data,'prediction_summary':list(Prediction.objects.filter(machine__owner=request.user).values('prediction').annotate(count=Count('id')))})
class SettingsView(APIView):
    def put(self,request):
        settings,_=UserSettings.objects.get_or_create(user=request.user)
        serializer=SettingsSerializer(settings,data=request.data,partial=True); serializer.is_valid(raise_exception=True); serializer.save()
        return Response(serializer.data)
    def get(self,request):
        settings,_=UserSettings.objects.get_or_create(user=request.user)
        return Response(SettingsSerializer(settings).data)
