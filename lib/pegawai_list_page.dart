import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/pegawai.dart';
import 'pegawai_add_page.dart';
import 'pegawai_edit_page.dart';
import 'pegawai_detail_page.dart';

class PegawaiListPage extends StatefulWidget {
  @override
  _PegawaiListPageState createState() => _PegawaiListPageState();
}

class _PegawaiListPageState extends State<PegawaiListPage> {
  List<Pegawai> pegawaiList = [];
  bool loading = true;
  bool _isRefreshing = false;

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

  @override
  void initState() {
    super.initState();
    fetchPegawai();
  }

  Future<void> fetchPegawai() async {
    setState(() => loading = true);
    pegawaiList = await ApiService.getPegawaiList();
    setState(() => loading = false);
  }

  Future<void> _refreshData() async {
    setState(() => _isRefreshing = true);
    await fetchPegawai();
    setState(() => _isRefreshing = false);
  }

  void deletePegawai(String id) async {
    final shouldDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus Pegawai'),
        content: Text('Apakah Anda yakin ingin menghapus pegawai ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      final res = await ApiService.deletePegawai(id);
      if (res['isSuccess']) {
        _showNotification('Data pegawai berhasil dihapus!', true);
        fetchPegawai();
      } else {
        _showNotification(res['message'], false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          "Daftar Pegawai",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.blue,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: fetchPegawai,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.push(context, MaterialPageRoute(builder: (_) => PegawaiAddPage()));
          if (added == true) {
            _showNotification('Data pegawai berhasil ditambahkan!', true);
            fetchPegawai();
          }
        },
        backgroundColor: Colors.blue,
        child: Icon(Icons.add, color: Colors.white),
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : pegawaiList.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 80, color: Colors.grey.shade400),
            SizedBox(height: 16),
            Text(
              'Belum ada data pegawai',
              style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
            ),
            SizedBox(height: 8),
            Text(
              'Tap + untuk menambah pegawai',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _refreshData,
        child: ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: pegawaiList.length,
          itemBuilder: (_, index) {
            final p = pegawaiList[index];
            return _buildPegawaiCard(p);
          },
        ),
      ),
    );
  }

  Widget _buildPegawaiCard(Pegawai p) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(25),
          ),
          child: p.gambarUrl.isNotEmpty
              ? ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: Image.network(p.gambarUrl, fit: BoxFit.cover),
          )
              : Icon(Icons.person, color: Colors.blue),
        ),
        title: Text(
          p.fullname,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(p.jabatan, style: TextStyle(color: Colors.grey.shade600)),
            SizedBox(height: 2),
            Text(p.email, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PegawaiDetailPage(pegawai: p)),
          );
        },
        trailing: PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: Colors.grey.shade600),
          onSelected: (value) {
            if (value == 'edit') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PegawaiEditPage(pegawai: p)),
              ).then((edited) {
                if (edited == true) {
                  _showNotification('Data pegawai berhasil diperbarui!', true);
                  fetchPegawai();
                }
              });
            } else if (value == 'delete') {
              deletePegawai(p.id);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(value: 'edit', child: Row(
              children: [
                Icon(Icons.edit, color: Colors.orange, size: 20),
                SizedBox(width: 8),
                Text('Edit'),
              ],
            )),
            PopupMenuItem(value: 'delete', child: Row(
              children: [
                Icon(Icons.delete, color: Colors.red, size: 20),
                SizedBox(width: 8),
                Text('Hapus'),
              ],
            )),
          ],
        ),
      ),
    );
  }
}