class Doctor {
  final String id, name, specialty, profile;
  const Doctor(this.id, this.name, this.specialty, this.profile);
  String get thumbnail => profile.replaceAll('.pdf', '.png');
}

const doctors = [
  Doctor(
    'sumant-gupta',
    'Dr. Sumant Gupta',
    'Chairman - MEDICAL ONCOLOGY, HEAMATOLOGY & BMT',
    'assets/marengo_sumant_gupta.pdf',
  ),
  Doctor(
    'anurag-aggarwal',
    'Dr. Anurag Aggarwal',
    'Director & HOD, Orthopaedics & Joint Replacement',
    'assets/marengo_anurag_aggarwal.pdf',
  ),
  Doctor(
    'sushma-sharma',
    'Dr. Sushma Sharma',
    'Programme Clinical Director, Neurology',
    'assets/marengo_sushma_sharma.pdf',
  ),
  Doctor(
    'ritesh-mongha',
    'Dr. Ritesh Mongha',
    'Clinical Director & Head of Department, Urology, Robotic Uro-oncology & Renal Transplant',
    'assets/marengo_ritesh_mongha.pdf',
  ),
  Doctor(
    'sameer-kumar',
    'Dr. (Brig.) Sameer Kumar',
    'Clinical Director & HOD, Cardiothoracic and Vascular Surgery',
    'assets/marengo_sameer_kumar.pdf',
  ),
  Doctor(
    'manu-shankar',
    'Dr. Manu Shankar',
    'Clinical Director, Minimal Invasive & General Surgery',
    'assets/marengo_manu_shankar.pdf',
  ),
  Doctor(
    'gajinder-goyal',
    'Dr. Gajinder Kumar Goyal',
    'Director, Department of Cardiology',
    'assets/marengo_gajinder_goyal.pdf',
  ),
  Doctor(
    'tarun-sharma',
    'Dr. Tarun Sharma',
    'Director, Neuro & Spine Surgery',
    'assets/marengo_tarun_sharma.pdf',
  ),
];
