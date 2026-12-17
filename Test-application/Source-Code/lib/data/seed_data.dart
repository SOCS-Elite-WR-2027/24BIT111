import '../models/follow_up_item.dart';
import '../models/organizer.dart';
import '../models/workshop.dart';

class SeedData {
  static List<Organizer> initialOrganizers() => const [
        Organizer(
          id: 'org-1',
          name: 'Meera Nair',
          phone: '+91 98401 23456',
          email: 'meera.nair@neighbourhood.org',
          neighbourhoodArea: 'Maple Street & Parkside',
          specialty: 'Urban Gardening & Composting',
          bio:
              'Coordinates weekend rooftop composting clinics and seed-swap meetups for apartment blocks.',
        ),
        Organizer(
          id: 'org-2',
          name: 'Arjun Rao',
          phone: '+91 98402 67890',
          email: 'arjun.rao@neighbourhood.org',
          neighbourhoodArea: 'Cedar Lane & Market Square',
          specialty: 'Bicycle & Tool Repair',
          bio:
              'Runs the monthly community fix-it cafe and teaches basic bicycle brake and chain maintenance.',
        ),
        Organizer(
          id: 'org-3',
          name: 'Priya Sharma',
          phone: '+91 98403 11223',
          email: 'priya.sharma@neighbourhood.org',
          neighbourhoodArea: 'Oakridge Community Hall',
          specialty: 'Digital Literacy & Youth Coding',
          bio:
              'Helps seniors with online safety and leads beginner Scratch and Python workshops for teens.',
        ),
        Organizer(
          id: 'org-4',
          name: 'David Chen',
          phone: '+91 98404 44556',
          email: 'david.chen@neighbourhood.org',
          neighbourhoodArea: 'Riverbend Block C',
          specialty: 'First Aid & Emergency Readiness',
          bio:
              'Certified community responder organizing CPR refreshers and neighbourhood preparedness drills.',
        ),
      ];

  static List<Workshop> initialWorkshops() {
    final now = DateTime.now();
    return [
      Workshop(
        id: 'ws-1',
        title: 'Balcony Composting & Soil Health',
        category: 'Gardening',
        description:
            'Hands-on session covering kitchen-waste bins, moisture balance, and seasonal herb planting.',
        location: 'Parkside Courtyard Gazebo',
        scheduledAt: now.add(const Duration(days: 2, hours: 3)),
        status: WorkshopStatus.planned,
        organizerId: 'org-1',
        participantCount: 18,
        notes: 'Bring 2L empty plastic containers if available; coco-peat provided.',
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
      Workshop(
        id: 'ws-2',
        title: 'Community Bike Tune-Up Clinic',
        category: 'Repair',
        description:
            'Free tire patching, gear indexing, and brake alignment for commuters and kids.',
        location: 'Cedar Lane Tool Shed',
        scheduledAt: now.add(const Duration(hours: 4)),
        status: WorkshopStatus.active,
        organizerId: 'org-2',
        participantCount: 14,
        notes: 'Pump #2 needs a new valve adapter; spare inner tubes stocked.',
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      Workshop(
        id: 'ws-3',
        title: 'Senior Smartphone & Scam Safety',
        category: 'Digital Literacy',
        description:
            'Step-by-step guidance on UPI safety, two-factor authentication, and spotting phishing links.',
        location: 'Oakridge Community Hall, Room B',
        scheduledAt: now.subtract(const Duration(days: 3)),
        status: WorkshopStatus.needsFollowUp,
        organizerId: 'org-3',
        participantCount: 22,
        notes: 'Three attendees requested printed large-font checklists for home use.',
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Workshop(
        id: 'ws-4',
        title: 'Neighbourhood First-Aid Refresher',
        category: 'Safety',
        description:
            'Practical bandaging, heat-stroke response, and emergency contact tree setup.',
        location: 'Riverbend Block C Lounge',
        scheduledAt: now.subtract(const Duration(days: 8)),
        status: WorkshopStatus.completed,
        organizerId: 'org-4',
        participantCount: 26,
        notes: 'All 26 residents completed practice stations; kit restocked.',
        updatedAt: now.subtract(const Duration(days: 7)),
      ),
    ];
  }

  static List<FollowUpItem> initialFollowUps() {
    final now = DateTime.now();
    return [
      FollowUpItem(
        id: 'fu-1',
        workshopId: 'ws-3',
        title: 'Print 25 large-font scam safety checklists',
        assigneeName: 'Priya Sharma',
        dueDate: now.add(const Duration(days: 1)),
        isResolved: false,
        note: 'Drop off copies at Oakridge reception desk for attendees.',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      FollowUpItem(
        id: 'fu-2',
        workshopId: 'ws-2',
        title: 'Replace Presta valve adapter on floor pump #2',
        assigneeName: 'Arjun Rao',
        dueDate: now.add(const Duration(days: 3)),
        isResolved: false,
        note: 'Hardware store on Market Square has brass adapters.',
        createdAt: now.subtract(const Duration(hours: 12)),
      ),
      FollowUpItem(
        id: 'fu-3',
        workshopId: 'ws-1',
        title: 'Confirm Parkside gazebo key pickup with caretaker',
        assigneeName: 'Meera Nair',
        dueDate: now.add(const Duration(days: 1)),
        isResolved: false,
        note: 'Setup starts 30 minutes before residents arrive.',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      FollowUpItem(
        id: 'fu-4',
        workshopId: 'ws-4',
        title: 'Restock sterile gauze and cold packs in Block C kit',
        assigneeName: 'David Chen',
        dueDate: now.subtract(const Duration(days: 5)),
        isResolved: true,
        note: 'Verified and sealed in the hall cabinet.',
        createdAt: now.subtract(const Duration(days: 7)),
      ),
    ];
  }
}
