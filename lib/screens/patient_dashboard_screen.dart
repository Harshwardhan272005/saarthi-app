
import 'package:flutter/material.dart';

class PatientDashboardScreen extends StatelessWidget {
  const PatientDashboardScreen({super.key});

  static const Color teal = Color(0xFF087E8B);
  static const Color dark = Color(0xFF17324D);
  static const Color muted = Color(0xFF8291A3);
  static const Color background = Color(0xFFF5F8FC);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        color: background,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              const SizedBox(height: 18),
              _welcomeBanner(),
              const SizedBox(height: 16),
              _locationSelector(),
              const SizedBox(height: 18),
              _healthcareCategories(),
              const SizedBox(height: 16),
              _searchBar(),
              const SizedBox(height: 16),
              _promotionBanner(),
              const SizedBox(height: 22),
              _sectionHeading('Quick Services'),
              const SizedBox(height: 12),
              _quickServices(),
              const SizedBox(height: 22),
              _sectionHeading('Upcoming Appointment'),
              const SizedBox(height: 12),
              _appointmentCard(),
              const SizedBox(height: 22),
              _sectionHeading('Health Insights'),
              const SizedBox(height: 12),
              _healthInsights(),
              const SizedBox(height: 22),
              _sectionHeading('Recent Activity'),
              const SizedBox(height: 12),
              _recentActivities(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          height: 43,
          width: 43,
          decoration: BoxDecoration(
            color: const Color(0xFFE0F5F2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.health_and_safety_rounded,
            color: teal,
            size: 29,
          ),
        ),
        const SizedBox(width: 9),
        const Expanded(
          child: Text(
            'Saarthi',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: dark,
            ),
          ),
        ),
        Stack(
          children: [
            IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: dark,
                size: 27,
              ),
            ),
            Positioned(
              right: 5,
              top: 3,
              child: Container(
                height: 18,
                width: 18,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Text(
                  '2',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 5),
        const CircleAvatar(
          radius: 20,
          backgroundColor: Color(0xFFDCE9EF),
          child: Icon(Icons.person, color: teal, size: 25),
        ),
      ],
    );
  }

  Widget _welcomeBanner() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFDDF7F7), Color(0xFF9CE1E5)],
        ),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, Harshwardhan 👋',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: dark,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Take care of your health today!',
                  style: TextStyle(fontSize: 12, color: dark),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.medical_services_rounded,
            size: 55,
            color: teal,
          ),
        ],
      ),
    );
  }

  Widget _locationSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          const Icon(Icons.location_on_rounded, color: teal, size: 24),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Jaipur, Rajasthan',
              style: TextStyle(
                color: dark,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          const Icon(Icons.keyboard_arrow_down_rounded, color: dark),
        ],
      ),
    );
  }

  Widget _healthcareCategories() {
    return Row(
      children: [
        _category('Doctors', Icons.person_rounded, const Color(0xFFE0F2FF),
            const Color(0xFF1689D5)),
        const SizedBox(width: 9),
        _category('Pharmacy', Icons.medical_services_rounded,
            const Color(0xFFDDF7EE), const Color(0xFF159D79)),
        const SizedBox(width: 9),
        _category('Labs', Icons.science_rounded, const Color(0xFFECE5FF),
            const Color(0xFF8057C9)),
        const SizedBox(width: 9),
        _category('Hospitals', Icons.local_hospital_rounded,
            const Color(0xFFFFE9D8), const Color(0xFFE77A25)),
      ],
    );
  }

  Widget _category(
    String title,
    IconData icon,
    Color bg,
    Color iconColor,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 27),
            const SizedBox(height: 5),
            FittedBox(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: dark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: dark),
          const SizedBox(width: 9),
          const Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search doctors, medicines, labs...',
                hintStyle: TextStyle(fontSize: 11, color: muted),
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.tune_rounded, color: dark),
          ),
        ],
      ),
    );
  }

  Widget _promotionBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF087E8B), Color(0xFF064F67)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Health\nOur Priority',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Get up to 20% OFF\non Health Checkups',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Explore  →',
                  style: TextStyle(
                    color: dark,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    backgroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.health_and_safety_rounded,
            color: Color(0xFF8BD9E5),
            size: 85,
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: dark,
          ),
        ),
        const Text(
          'See All  →',
          style: TextStyle(
            color: teal,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _quickServices() {
    return Row(
      children: [
        _service('Book', 'Appointment', Icons.calendar_month_rounded,
            const Color(0xFFDDF1FF), const Color(0xFF1689D5)),
        const SizedBox(width: 9),
        _service('Order', 'Medicines', Icons.medication_rounded,
            const Color(0xFFDDF7EE), const Color(0xFF159D79)),
        const SizedBox(width: 9),
        _service('Book', 'Lab Tests', Icons.science_rounded,
            const Color(0xFFECE5FF), const Color(0xFF8057C9)),
        const SizedBox(width: 9),
        _service('Health', 'Records', Icons.medical_services_rounded,
            const Color(0xFFFFE9D8), const Color(0xFFE77A25)),
      ],
    );
  }

  Widget _service(
    String first,
    String second,
    IconData icon,
    Color bg,
    Color iconColor,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, size: 27, color: iconColor),
            const SizedBox(height: 7),
            Text(
              first,
              style: const TextStyle(
                fontSize: 10,
                color: dark,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              second,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: dark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _appointmentCard() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFE1F8EF),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFC7EDE0)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 29,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.person_rounded,
              size: 38,
              color: teal,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dr. Priya Sharma',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: dark,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Cardiologist',
                  style: TextStyle(fontSize: 11, color: dark),
                ),
                SizedBox(height: 6),
                Text(
                  '📅 Jan 5, 2027 • 10:30 AM',
                  style: TextStyle(fontSize: 10, color: dark),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFB7F1C5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Confirmed',
              style: TextStyle(
                color: Color(0xFF187C4B),
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _healthInsights() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFDDF1FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.monitor_weight_rounded,
              color: Color(0xFF1689D5),
              size: 27,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Weight',
                    style: TextStyle(fontSize: 12, color: muted)),
                SizedBox(height: 3),
                Text(
                  '72 kg',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: dark,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Last updated: 28 Dec 2026',
                  style: TextStyle(fontSize: 9, color: muted),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.show_chart_rounded,
            color: Color(0xFF1689D5),
            size: 55,
          ),
        ],
      ),
    );
  }

  Widget _recentActivities() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _activity(
            Icons.check_circle_rounded,
            const Color(0xFF159D79),
            'Appointment booked',
            'with Dr. Priya Sharma',
            '2h ago',
          ),
          const Divider(height: 1, color: Color(0xFFEDF1F5)),
          _activity(
            Icons.medication_rounded,
            const Color(0xFF8057C9),
            'Medicine order placed',
            '(Paracetamol 500mg)',
            '1d ago',
          ),
          const Divider(height: 1, color: Color(0xFFEDF1F5)),
          _activity(
            Icons.science_rounded,
            const Color(0xFF1689D5),
            'Lab test booked',
            '(Full Body Checkup)',
            '2d ago',
          ),
        ],
      ),
    );
  }

  Widget _activity(
    IconData icon,
    Color color,
    String title,
    String subtitle,
    String time,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Icon(icon, color: color, size: 27),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: dark),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: const TextStyle(fontSize: 10, color: muted),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFEDF1F5)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.025),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }
}
