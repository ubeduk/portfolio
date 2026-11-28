-- Optional: Run after schema.sql to pre-populate your portfolio tables

insert into public.profile (id, name, title, tagline, bio, location, email, phone, linkedin_url, available_for_work, years_experience)
values (
  'main',
  'Ubed Kazi',
  'Software Developer · Flutter Specialist',
  'Building scalable, high-performance mobile applications with clean interfaces, thoughtful motion, and production-grade engineering.',
  'I specialize in creating scalable, user-friendly apps with clean UI, smooth performance, and strong backend integrations across logistics, community services, education systems, SaaS tools, and utility platforms.',
  'Bhavnagar, India',
  'Ubedkazii5151@gmail.com',
  '+91 7041038720',
  'https://www.linkedin.com/in/kazi-ubed-5151uk',
  true,
  '2+'
)
on conflict (id) do nothing;

insert into public.skills (name, level, category, sort_order) values
  ('Flutter & Dart', 95, 'core', 1),
  ('State Management', 92, 'core', 2),
  ('REST API Integration', 90, 'core', 3),
  ('Firebase', 88, 'core', 4),
  ('Performance Optimization', 86, 'core', 5),
  ('UI/UX Implementation', 90, 'core', 6),
  ('Next.js & React', 80, 'core', 7),
  ('Git & GitHub', 90, 'tool', 8),
  ('Figma', 85, 'tool', 9),
  ('Canva', 85, 'tool', 10),
  ('VS Code', 95, 'tool', 11),
  ('Android Studio', 90, 'tool', 12),
  ('Postman', 90, 'tool', 13);

insert into public.projects (slug, title, category, short_description, description, stack, highlights, live, sort_order) values
  ('open-fashion', 'Open Fashion App', 'E-commerce', 'Full-featured fashion e-commerce built for performance and scale.', 'A production-ready fashion e-commerce mobile application with clean catalog browsing, cart, checkout flows and a Node.js backend. State managed with GetX for reactive, efficient updates.', array['Flutter','Node.js','GetX','REST API'], array['Reactive state with GetX','Custom UI components','Smooth image-heavy lists'], false, 1),
  ('drone-logistics', 'Drone Logistics App', 'Logistics · Real-time', 'Drone selling, renting and real-time logistics with camera integration.', 'A logistics platform for drone operators featuring real-time telemetry, Python-powered camera integration, and an end-to-end selling & renting workflow with secure payments.', array['Flutter','Python','Real-time APIs','Firebase'], array['Real-time data stream','Python camera integration','Rental workflow'], false, 2),
  ('jub-service', 'JUB Service App', 'Community · LIVE', 'Live on Google Play — community service management platform.', 'A live, production community service app serving the Ziaat community with event flows, announcements, user profiles and admin tooling. Currently on the Google Play Store.', array['Flutter','Firebase','REST API','Push Notifications'], array['Live on Play Store','Role-based access','Push notifications'], true, 3),
  ('madrasa', 'Madrasa Management App', 'Education · LIVE', 'End-to-end management system for Madrasa institutions.', 'A complete management system handling student records, attendance, curriculum tracking and staff coordination. Deployed and actively used in production.', array['Flutter','Firebase','Cloud Functions','REST API'], array['Live deployment','Attendance tracking','Role-based modules'], true, 4),
  ('mosque-noor', 'Mosque Aqsa App', 'Utility · Community', 'A complete companion app for daily Islamic practice.', 'Noor brings prayer times, Qaza calculator, full Quran read & play, Qibla finder and Azan notifications into one beautifully minimal experience.', array['Flutter','Location APIs','Audio Engine','Notifications'], array['Namaz times','Qaza calculator','Quran read & audio','Qibla finder','Azan notifications'], false, 5),
  ('simplifyte', 'Simplifyte SaaS App', 'SaaS · Productivity', 'Role-based SaaS platform with task, time and client management.', 'An all-in-one SaaS productivity tool: role-based authentication, task manager, time logger, and client data system designed for growing teams.', array['Flutter','REST API','Auth','State Management'], array['Role-based system','Task manager','Time logger','Client data system'], false, 6),
  ('waqt_e_namaz', 'Waqt-e-Namaz', 'Islamic Utility · Role-Based System', 'Real-time namaz scheduling powered by Supabase.', 'A full-featured mosque and prayer management system with role-based access. Admins control namaz timings, takvim schedules, Eid-ul-Fitr prayers, azan timing, and masjid data. Built with Supabase real-time database.', array['Flutter','Supabase','Realtime','PostgreSQL'], array['Admin dashboard control','Live database sync (Supabase)','Prayer + takvim scheduling','Masjid CRUD operations'], false, 7),
  ('gym_management', 'Gym Management System', 'Fitness SaaS · Role-Based System', 'A trainer-client fitness management app with session tracking and personalized plans.', 'A role-based gym management application designed for trainers to manage their clients efficiently with punch-in/punch-out tracking and personalized workout/diet plans.', array['Flutter','REST API','State Management','Backend Integration'], array['Trainer & Client role system','Session punch-in / punch-out tracking','Workout plan management','Diet plan assignment','Client progress tracking'], false, 8),
  ('doctor_patient', 'Doctor Patient App', 'HealthTech · Full Platform', 'A complete doctor-patient ecosystem with booking, reviews, and consultation features.', 'A full-featured healthcare platform connecting doctors and patients with verification workflows, real-time availability, live reviews, and call-based appointment scheduling.', array['Flutter','REST API','Role-Based System','Backend Services'], array['Doctor & Patient role-based system','Doctor listing & profile management','Appointment booking & scheduling','Live doctor reviews & ratings','Call-based appointment feature'], false, 9)
on conflict (slug) do nothing;

insert into public.experiences (company, role, period, duration, is_current, points, tags, metrics, sort_order) values
  ('Ziaat Technolabs', 'Flutter Developer', 'Oct 2024 — Present', '8+ months', true, array['Built 3 production applications (2 live on Google Play + 1 internal)','End-to-end REST API integration and state management architecture','Performance optimization: faster cold starts, smoother scrolling, lower memory'], array['Flutter','Firebase','REST','GetX'], '[{"v":"3","k":"Apps"},{"v":"2","k":"Live"},{"v":"8mo","k":"Tenure"}]'::jsonb, 1),
  ('Usha Neuros', 'Flutter Developer · Drone Systems', 'Logistics Drone Project', 'Contract', false, array['Built a logistics drone mobile application with real-time systems','Integrated Python-based camera pipelines with Flutter UI','Designed reliable flows for drone selling and renting'], array['Flutter','Python','Real-time'], '[{"v":"1","k":"App"},{"v":"Real-time","k":"Systems"},{"v":"Py","k":"Integrations"}]'::jsonb, 2),
  ('Rudra IT Hub', 'Mobile Development Intern', '6 Months Internship', '6 months', false, array['Structured mobile development training across core modules','Delivered UI modules and contributed to internal projects'], array['Mobile','UI','Foundations'], '[{"v":"6mo","k":"Training"},{"v":"UI","k":"Modules"}]'::jsonb, 3);
