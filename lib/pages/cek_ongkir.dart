import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dropdown_search/dropdown_search.dart';
import '../providers/ongkir_providers.dart';
import '../models/province.dart';
import '../models/city.dart';
import '../models/cost.dart';

class CekOngkirScreen extends StatefulWidget {
  const CekOngkirScreen({Key? key}) : super(key: key);

  @override
  State<CekOngkirScreen> createState() => _CekOngkirScreenState();
}

class _CekOngkirScreenState extends State<CekOngkirScreen> {
  final TextEditingController _weightController = TextEditingController(
    text: '1',
  );

  final List<double> _presetWeights = [0.5, 1.0, 2.0, 3.0, 5.0];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OngkirProvider>().fetchProvinces();
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  void _onPresetSelected(double weight, OngkirProvider provider) {
    setState(() {
      _weightController.text =
          weight % 1 == 0 ? weight.toInt().toString() : weight.toString();
    });
    provider.setWeightKg(weight);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3EFE6), // Warm soft background referensi
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Consumer<OngkirProvider>(
                builder: (context, provider, child) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 26),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDF9), // Main warm card background
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0A000000),
                          blurRadius: 30,
                          offset: Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header Title
                        _buildHeader(provider),
                        const SizedBox(height: 22),

                        // WIDGET ATAS: Daerah Asal & Daerah Tujuan
                        _buildLocationsWidget(provider),
                        const SizedBox(height: 22),

                        // WIDGET TENGAH: Inputan Berat Paket
                        _buildWeightWidget(provider),
                        const SizedBox(height: 24),

                        // Error Banner jika ada
                        if (provider.errorMessage != null)
                          _buildErrorBanner(provider.errorMessage!),

                        // WIDGET BAWAH: Total Perhitungan Secara Keseluruhan
                        _buildTotalCalculationWidget(provider),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================
  Widget _buildHeader(OngkirProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox(width: 32),
        const Text(
          'Kalkulator Ongkos Kirim',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF382E2B),
            letterSpacing: -0.2,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.refresh, size: 20, color: Color(0xFF7A6E67)),
          tooltip: 'Reset Form',
          onPressed: () {
            provider.reset();
            _weightController.text = '1';
            provider.fetchProvinces();
          },
        ),
      ],
    );
  }

  // ==========================================
  // WIDGET ATAS: DAERAH ASAL & TUJUAN
  // ==========================================
  Widget _buildLocationsWidget(OngkirProvider provider) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F4EC),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bagian Asal
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.flight_takeoff,
                    size: 14, color: Colors.blue),
              ),
              const SizedBox(width: 8),
              const Text(
                'Daerah Asal',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF382E2B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildDropdownProvince(
            hint: 'Pilih Provinsi Asal',
            selected: provider.selectedOriginProvince,
            items: provider.provinces,
            onChanged: provider.setOriginProvince,
          ),
          const SizedBox(height: 10),
          _buildDropdownCity(
            hint: 'Pilih Kota Asal',
            selected: provider.selectedOriginCity,
            items: provider.originCities,
            enabled: provider.originCities.isNotEmpty,
            onChanged: provider.setOriginCity,
          ),

          // Divider Arah
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(child: Divider(color: Colors.grey.shade300)),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x0F000000),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.arrow_downward,
                      size: 14, color: Color(0xFF7A6E67)),
                ),
                Expanded(child: Divider(color: Colors.grey.shade300)),
              ],
            ),
          ),

          // Bagian Tujuan
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.flight_land,
                    size: 14, color: Colors.green),
              ),
              const SizedBox(width: 8),
              const Text(
                'Daerah yang Dituju',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF382E2B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildDropdownProvince(
            hint: 'Pilih Provinsi Tujuan',
            selected: provider.selectedDestProvince,
            items: provider.provinces,
            onChanged: provider.setDestProvince,
          ),
          const SizedBox(height: 10),
          _buildDropdownCity(
            hint: 'Pilih Kota Tujuan',
            selected: provider.selectedDestCity,
            items: provider.destinationCities,
            enabled: provider.destinationCities.isNotEmpty,
            onChanged: provider.setDestCity,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // WIDGET TENGAH: INPUTAN BERAT PAKET
  // ==========================================
  Widget _buildWeightWidget(OngkirProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Berat Paket',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF382E2B),
              ),
            ),
            Text(
              '${provider.weightKg % 1 == 0 ? provider.weightKg.toInt() : provider.weightKg} kg (${provider.weight} gram)',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF8F7E75),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Text input field modern ala referensi
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEBE6DC)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: _weightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2A1C19),
            ),
            decoration: const InputDecoration(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              border: InputBorder.none,
              prefixIcon: Icon(Icons.scale_rounded, color: Color(0xFFBA3CCF)),
              suffixText: 'kg',
              suffixStyle: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF7A6E67),
              ),
            ),
            onChanged: (val) {
              final sanitized = val.replaceAll(',', '.').trim();
              final parsed = double.tryParse(sanitized) ?? 1.0;
              provider.setWeightKg(parsed);
            },
          ),
        ),
        const SizedBox(height: 12),

        // Preset Chips ala Down Payment (5%, 10%, 15%, 20%, 25%) di referensi
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F4EC),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _presetWeights.map((w) {
              final isSelected = (provider.weightKg - w).abs() < 0.05;
              final label = w % 1 == 0 ? '${w.toInt()}kg' : '${w}kg';
              return Expanded(
                child: GestureDetector(
                  onTap: () => _onPresetSelected(w, provider),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: isSelected
                          ? const [
                              BoxShadow(
                                color: Color(0x0F000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              )
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected
                              ? const Color(0xFF2A1C19)
                              : const Color(0xFF8F7E75),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // WIDGET PALING BAWAH: TOTAL PERHITUNGAN
  // ==========================================
  Widget _buildTotalCalculationWidget(OngkirProvider provider) {
    if (provider.isLoadingCosts) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFF4ECFA),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Column(
          children: [
            CircularProgressIndicator(color: Color(0xFFBA3CCF)),
            SizedBox(height: 14),
            Text(
              'Menghitung tarif dari API...',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF5D2468),
              ),
            ),
          ],
        ),
      );
    }

    if (provider.costs.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F4EC),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Column(
          children: [
            Icon(Icons.local_shipping_outlined,
                size: 32, color: Color(0xFF8F7E75)),
            SizedBox(height: 8),
            Text(
              'Pilih daerah asal & tujuan untuk melihat tarif',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF8F7E75),
              ),
            ),
          ],
        ),
      );
    }

    final selected = provider.selectedCost ?? provider.costs.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Kartu Utama Total Biaya (Desain Ungu Pastel seperti Kartu $2,946 di Referensi)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFE9D5FF), Color(0xFFDCC1FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22BA3CCF),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Logo/Watermark halus di pojok kanan atas
              Positioned(
                right: -10,
                top: -10,
                child: Opacity(
                  opacity: 0.12,
                  child: Icon(
                    Icons.local_shipping_rounded,
                    size: 96,
                    color: Colors.purple.shade900,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selected.formattedPrice,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF38144C),
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0x8CFFFFFF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          selected.courierName,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF38144C),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Total Ongkos Kirim',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B487F),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Dropdown Pilihan Layanan / Paket Kurir
        _buildCourierSelector(provider),
        const SizedBox(height: 16),

        // Rincian Detail Transaksi (Tabel Summary ala Bagian Bawah Referensi)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F4EC),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              _buildSummaryRow(
                label: 'Layanan',
                value: '${selected.courierName} - ${selected.service}',
              ),
              const SizedBox(height: 10),
              _buildSummaryRow(
                label: 'Estimasi Pengiriman',
                value: '${selected.etd.isEmpty ? '-' : selected.etd} hari',
              ),
              const SizedBox(height: 10),
              _buildSummaryRow(
                label: 'Berat Terhitung',
                value:
                    '${provider.weightKg % 1 == 0 ? provider.weightKg.toInt() : provider.weightKg} kg',
              ),
              const Divider(height: 20, color: Color(0xFFE2DDD3)),
              _buildSummaryRow(
                label: 'Total Biaya',
                value: selected.formattedPrice,
                isBold: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Tombol CTA ala "Get pre-approved" di Referensi
        Container(
          height: 52,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFC441D6), Color(0xFF9E23BC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55BA3CCF),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: const Color(0xFF38144C),
                    content: Text(
                      'Pilihan disimpan: ${selected.courierName} (${selected.formattedPrice})',
                    ),
                  ),
                );
              },
              child: const Center(
                child: Text(
                  'Gunakan Layanan Ini',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // DROPDOWN SELECTOR KOMPONEN
  // ==========================================
  Widget _buildCourierSelector(OngkirProvider provider) {
    return DropdownSearch<ShippingCost>(
      items: provider.costs,
      selectedItem: provider.selectedCost ?? provider.costs.first,
      onChanged: provider.setSelectedCost,
      dropdownDecoratorProps: DropDownDecoratorProps(
        dropdownSearchDecoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          filled: true,
          fillColor: Colors.white,
          labelText: 'Pilih Layanan / Paket',
          labelStyle:
              const TextStyle(fontSize: 13, color: Color(0xFF7A6E67)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFEBE6DC)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFEBE6DC)),
          ),
        ),
      ),
      popupProps: PopupProps.modalBottomSheet(
        showSearchBox: true,
        searchFieldProps: const TextFieldProps(
          decoration: InputDecoration(
            hintText: 'Cari kurir...',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        modalBottomSheetProps: const ModalBottomSheetProps(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
        ),
        itemBuilder: (context, item, isSelected) {
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFE9D5FF),
              child: Text(
                item.courierCode.toUpperCase().padRight(3).substring(0, 3),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF38144C),
                ),
              ),
            ),
            title: Text('${item.courierName} - ${item.service}'),
            subtitle: Text('${item.formattedPrice} • ${item.etd} hari'),
            selected: isSelected,
          );
        },
      ),
      filterFn: (item, filter) =>
          item.label.toLowerCase().contains(filter.toLowerCase()),
    );
  }

  Widget _buildDropdownProvince({
    required String hint,
    required Province? selected,
    required List<Province> items,
    required ValueChanged<Province?> onChanged,
  }) {
    return DropdownSearch<Province>(
      items: items,
      selectedItem: selected,
      onChanged: onChanged,
      dropdownDecoratorProps: DropDownDecoratorProps(
        dropdownSearchDecoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          filled: true,
          fillColor: Colors.white,
          hintText: hint,
          hintStyle:
              const TextStyle(fontSize: 13, color: Color(0xFF9E9289)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFEBE6DC)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFEBE6DC)),
          ),
        ),
      ),
      popupProps: PopupProps.modalBottomSheet(
        showSearchBox: true,
        modalBottomSheetProps: const ModalBottomSheetProps(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
        ),
        itemBuilder: (context, item, isSelected) =>
            ListTile(title: Text(item.province), selected: isSelected),
      ),
      filterFn: (item, filter) =>
          item.province.toLowerCase().contains(filter.toLowerCase()),
    );
  }

  Widget _buildDropdownCity({
    required String hint,
    required City? selected,
    required List<City> items,
    required bool enabled,
    required ValueChanged<City?> onChanged,
  }) {
    return DropdownSearch<City>(
      items: items,
      selectedItem: selected,
      enabled: enabled,
      onChanged: onChanged,
      dropdownDecoratorProps: DropDownDecoratorProps(
        dropdownSearchDecoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          filled: true,
          fillColor: enabled ? Colors.white : const Color(0xFFEDE9E0),
          hintText: hint,
          hintStyle:
              const TextStyle(fontSize: 13, color: Color(0xFF9E9289)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFEBE6DC)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFEBE6DC)),
          ),
        ),
      ),
      popupProps: PopupProps.modalBottomSheet(
        showSearchBox: true,
        modalBottomSheetProps: const ModalBottomSheetProps(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
        ),
        itemBuilder: (context, item, isSelected) => ListTile(
          title: Text(item.fullName),
          subtitle: Text('Kode Pos: ${item.zipCode}'),
          selected: isSelected,
        ),
      ),
      filterFn: (item, filter) =>
          item.fullName.toLowerCase().contains(filter.toLowerCase()),
    );
  }

  Widget _buildSummaryRow({
    required String label,
    required String value,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 14 : 13,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
            color: isBold ? const Color(0xFF2A1C19) : const Color(0xFF7A6E67),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 16 : 13,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
            color: isBold ? const Color(0xFF38144C) : const Color(0xFF2A1C19),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDE8E8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 18, color: Colors.red),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
