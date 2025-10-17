import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../models/pegawai.dart';
import 'dart:io';

class PegawaiEditPage extends StatefulWidget {
  final Pegawai pegawai;
  PegawaiEditPage({required this.pegawai});

  @override
  _PegawaiEditPageState createState() => _PegawaiEditPageState();
}

class _PegawaiEditPageState extends State<PegawaiEditPage> {
  late TextEditingController fullnameController;
  late TextEditingController emailController;
  late TextEditingController noHpController;
  late TextEditingController alamatController;
  late TextEditingController jabatanController;
  late TextEditingController tglLahirController;
  File? _selectedImage;
  bool _isImageRemoved = false;
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();

  void _showNotification(String message, bool isSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Future<void> _showImageSourceDialog() async {
    await showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 16),
              Text(
                "Pilih Sumber Foto",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700,
                ),
              ),
              SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.photo_library, color: Colors.blue, size: 24),
                ),
                title: Text("Galeri", style: TextStyle(fontWeight: FontWeight.w500)),
                subtitle: Text("Pilih foto dari galeri"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              Divider(height: 1),
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.camera_alt, color: Colors.green, size: 24),
                ),
                title: Text("Kamera", style: TextStyle(fontWeight: FontWeight.w500)),
                subtitle: Text("Ambil foto dengan kamera"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _isImageRemoved = false;
        });
        _showNotification('Foto berhasil dipilih!', true);
      }
    } catch (e) {
      print('Error picking image: $e');
      _showNotification('Gagal memilih foto', false);
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _isImageRemoved = true;
    });
    _showNotification('Foto dihapus', true);
  }

  Future<void> _selectDate() async {
    DateTime initialDate = DateTime.now();
    if (tglLahirController.text.isNotEmpty) {
      try {
        List<String> dateParts = tglLahirController.text.split('-');
        if (dateParts.length == 3) {
          initialDate = DateTime(
              int.parse(dateParts[0]),
              int.parse(dateParts[1]),
              int.parse(dateParts[2])
          );
        }
      } catch (e) {
        print('Error parsing date: $e');
      }
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final formattedDate = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      setState(() {
        tglLahirController.text = formattedDate;
      });
    }
  }

  void editPegawai() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Prepare data for API
      Map<String, String> body = {
        'id': widget.pegawai.id.toString(),
        'fullname': fullnameController.text,
        'email': emailController.text,
        'no_hp': noHpController.text,
        'alamat': alamatController.text,
        'tgl_lahir': tglLahirController.text,
        'jabatan': jabatanController.text,
      };

      // Handle image scenarios
      String? imagePath;

      if (_isImageRemoved) {
        // Case 1: User wants to remove image
        imagePath = ''; // Empty string indicates removal
        body['remove_image'] = '1'; // Explicitly tell backend to remove image
      } else if (_selectedImage != null) {
        // Case 2: User selected new image
        imagePath = _selectedImage!.path;
        body['remove_image'] = '0'; // Not removing, just replacing
      } else {
        // Case 3: No change to image
        imagePath = null;
        body['remove_image'] = '0'; // Not removing
      }

      print('Sending update - imageRemoved: $_isImageRemoved, selectedImage: ${_selectedImage != null}');

      final res = await ApiService.editPegawai(body, imagePath);

      if (res['isSuccess']) {
        
        Future.delayed(Duration(milliseconds: 1500), () {
          Navigator.pop(context, true);
        });
      } else {
        _showNotification(res['message'] ?? 'Gagal memperbarui data', false);
      }
    } catch (e) {
      print('Error in editPegawai: $e');
      _showNotification('Terjadi kesalahan: $e', false);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fullnameController = TextEditingController(text: widget.pegawai.fullname);
    emailController = TextEditingController(text: widget.pegawai.email);
    noHpController = TextEditingController(text: widget.pegawai.noHp);
    alamatController = TextEditingController(text: widget.pegawai.alamat);
    jabatanController = TextEditingController(text: widget.pegawai.jabatan);
    tglLahirController = TextEditingController(text: widget.pegawai.tglLahir);

    // Initialize image removal status
    _isImageRemoved = widget.pegawai.gambarUrl.isEmpty;
  }

  @override
  Widget build(BuildContext context) {
    // Debug current state
    print('Build - selectedImage: $_selectedImage, isImageRemoved: $_isImageRemoved, existingImage: ${widget.pegawai.gambarUrl}');

    // Tentukan apakah harus menampilkan form input gambar atau gambar yang ada
    final bool showImageInput = _selectedImage == null &&
        (_isImageRemoved || widget.pegawai.gambarUrl.isEmpty);

    return Scaffold(
      appBar: AppBar(
        title: Text("Edit Pegawai", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.blue,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      backgroundColor: Colors.grey.shade50,
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // Image Picker Section
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Foto Profil',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    SizedBox(height: 16),

                    if (!showImageInput)
                      Stack(
                        children: [
                          Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: _selectedImage != null
                                  ? Image.file(_selectedImage!, fit: BoxFit.cover)
                                  : (widget.pegawai.gambarUrl.isNotEmpty && !_isImageRemoved)
                                  ? Image.network(
                                widget.pegawai.gambarUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey.shade200,
                                    child: Icon(Icons.person, size: 50, color: Colors.grey.shade400),
                                  );
                                },
                              )
                                  : Container(
                                color: Colors.grey.shade200,
                                child: Icon(Icons.person, size: 50, color: Colors.grey.shade400),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: _removeImage,
                              child: Container(
                                padding: EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.close, size: 18, color: Colors.white),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 8,
                            left: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _showImageSourceDialog,
                              child: Container(
                                margin: EdgeInsets.symmetric(horizontal: 20),
                                padding: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  "Ganti Foto",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Container(
                        width: double.infinity,
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _showImageSourceDialog,
                              child: Container(
                                height: 120,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                    style: BorderStyle.solid,
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_photo_alternate,
                                      size: 40,
                                      color: Colors.grey.shade400,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Klik untuk memasukkan foto",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade600,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      "Dari galeri atau kamera",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              "Foto bersifat optional",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 16),

              // Form Fields
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildTextField(fullnameController, "Nama Lengkap", Icons.person),
                    SizedBox(height: 12),
                    _buildTextField(emailController, "Email", Icons.email),
                    SizedBox(height: 12),
                    _buildTextField(noHpController, "No HP", Icons.phone),
                    SizedBox(height: 12),
                    _buildTextField(alamatController, "Alamat", Icons.location_on, maxLines: 2),
                    SizedBox(height: 12),
                    // Date Picker Field
                    TextFormField(
                      controller: tglLahirController,
                      readOnly: true,
                      onTap: _selectDate,
                      decoration: InputDecoration(
                        labelText: "Tanggal Lahir",
                        prefixIcon: Icon(Icons.calendar_today, color: Colors.grey.shade600),
                        suffixIcon: Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        hintText: "Pilih tanggal",
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Tanggal lahir harus diisi';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 12),
                    _buildTextField(jabatanController, "Jabatan", Icons.work),
                  ],
                ),
              ),
              SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                  onPressed: editPegawai,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: Text(
                    "Simpan Perubahan",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey.shade600),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '$label harus diisi';
        }
        return null;
      },
    );
  }
}