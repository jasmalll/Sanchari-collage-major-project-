import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../../router/routes.dart';
import '../../services/document_picker.dart';

const _maxUploadBytes = 5 * 1024 * 1024;

const _docLabels = <String, String>{
  'id_proof': 'ID proof (Aadhaar / passport / voter ID)',
  'business_registration': 'Business registration certificate',
};

class OrganizerOnboardingScreen extends ConsumerWidget {
  const OrganizerOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organizer = ref.watch(currentOrganizerProfileProvider);
    final isOffline = organizer.hasError && SanchariFailure.from(organizer.error!).isOffline;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Become an Organizer'),
        leading: BackButton(
          onPressed: () => context.canPop() ? context.pop() : context.go(Routes.profile),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            SanchariOfflineBanner(isOffline: isOffline),
            Expanded(
              child: organizer.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: SanchariShimmerSkeleton.list(count: 4),
                ),
                error: (e, _) => SanchariErrorState(
                  message: SanchariFailure.from(e).message,
                  onRetry: () => ref.invalidate(currentOrganizerProfileProvider),
                ),
                data: (o) => _Body(organizer: o),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.organizer});

  final OrganizerProfile? organizer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = organizer;
    final profile = ref.watch(currentUserProfileProvider).valueOrNull;
    final canEdit = o == null || o.verificationStatus == 'rejected';

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (o != null) ...[
          _StatusCard(organizer: o, isOrganizerRole: profile?.isOrganizer ?? false),
          const SizedBox(height: AppSpacing.md),
        ] else
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              'Tell us about your business. An admin reviews every application before you can publish trips.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        if (canEdit) ...[
          _KycForm(
            key: ValueKey(o?.id ?? 'new'),
            existing: o,
            defaultEmail: profile?.email,
            defaultPhone: profile?.phone,
            userId: profile?.id,
          ),
          const SizedBox(height: AppSpacing.lg),
        ] else if (o != null) ...[
          _Summary(organizer: o),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (o != null && profile != null)
          _DocumentsSection(
            organizer: o,
            userId: profile.id,
            canUpload: o.verificationStatus != 'approved',
          ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.organizer, required this.isOrganizerRole});

  final OrganizerProfile organizer;
  final bool isOrganizerRole;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = organizer.verificationStatus;
    final (icon, headline, detail) = switch (status) {
      'approved' => (
          Icons.verified_outlined,
          'You are verified',
          isOrganizerRole
              ? 'Your organizer account is active.'
              : 'Your organizer role is being activated. This screen updates automatically.',
        ),
      'rejected' => (
          Icons.error_outline,
          'Application needs changes',
          'Update your details and documents below, then resubmit.',
        ),
      _ => (
          Icons.hourglass_top_outlined,
          'Under review',
          'We are reviewing your application. You will be notified once it is decided.',
        ),
    };
    final remarks = organizer.verificationRemarks;
    return SanchariSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Icon(icon),
              Expanded(child: Text(headline, style: theme.textTheme.titleMedium)),
              SanchariStatusBadge(status),
            ],
          ),
          Text(detail),
          if (status == 'rejected' && remarks != null && remarks.trim().isNotEmpty)
            Text('Reviewer remarks: $remarks', style: theme.textTheme.bodyMedium),
          if (status == 'approved' && isOrganizerRole)
            SanchariPrimaryButton(
              label: 'Open organizer portal',
              onPressed: () => context.go(Routes.organizer),
            ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.organizer});

  final OrganizerProfile organizer;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String? value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 120, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
              Expanded(child: Text((value == null || value.isEmpty) ? '—' : value)),
            ],
          ),
        );
    return SanchariSurfaceCard(
      child: Column(
        children: [
          row('Business', organizer.businessName),
          row('Description', organizer.description),
          row('GSTIN', organizer.gstNumber),
          row('PAN', organizer.panNumber),
          row('Support email', organizer.supportEmail),
          row('Support phone', organizer.supportPhone),
        ],
      ),
    );
  }
}

class _KycForm extends ConsumerStatefulWidget {
  const _KycForm({
    super.key,
    required this.existing,
    required this.defaultEmail,
    required this.defaultPhone,
    required this.userId,
  });

  final OrganizerProfile? existing;
  final String? defaultEmail;
  final String? defaultPhone;
  final String? userId;

  @override
  ConsumerState<_KycForm> createState() => _KycFormState();
}

class _KycFormState extends ConsumerState<_KycForm> {
  final _formKey = GlobalKey<FormState>();
  late final _business = TextEditingController(text: widget.existing?.businessName ?? '');
  late final _description = TextEditingController(text: widget.existing?.description ?? '');
  late final _gst = TextEditingController(text: widget.existing?.gstNumber ?? '');
  late final _pan = TextEditingController(text: widget.existing?.panNumber ?? '');
  late final _email =
      TextEditingController(text: widget.existing?.supportEmail ?? widget.defaultEmail ?? '');
  late final _phone =
      TextEditingController(text: widget.existing?.supportPhone ?? widget.defaultPhone ?? '');
  bool _busy = false;

  @override
  void dispose() {
    _business.dispose();
    _description.dispose();
    _gst.dispose();
    _pan.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final userId = widget.userId;
    if (userId == null || !_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(profileRepositoryProvider).saveOrganizerProfile(
            userId: userId,
            businessName: _business.text,
            description: _description.text,
            gstNumber: _gst.text,
            panNumber: _pan.text,
            supportEmail: _email.text,
            supportPhone: _phone.text,
          );
      ref.invalidate(currentOrganizerProfileProvider);
      if (!mounted) return;
      SanchariToast.success(context, 'Details saved. Now upload your documents.');
    } on SanchariFailure catch (e) {
      if (mounted) SanchariToast.error(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final resubmit = widget.existing != null;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text('Business details', style: Theme.of(context).textTheme.titleMedium),
          SanchariTextField(
            label: 'Business name',
            controller: _business,
            validator: (v) => Validators.required(v, 'Business name'),
            enabled: !_busy,
          ),
          SanchariTextField(label: 'Description', controller: _description, enabled: !_busy),
          SanchariTextField(
            label: 'GST number (optional)',
            controller: _gst,
            validator: Validators.gstNumber,
            enabled: !_busy,
          ),
          SanchariTextField(
            label: 'PAN number',
            controller: _pan,
            validator: Validators.panNumber,
            enabled: !_busy,
          ),
          SanchariTextField(
            label: 'Support email',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
            enabled: !_busy,
          ),
          SanchariTextField(
            label: 'Support phone',
            controller: _phone,
            keyboardType: TextInputType.phone,
            validator: Validators.requiredPhone,
            enabled: !_busy,
          ),
          SanchariPrimaryButton(
            label: resubmit ? 'Resubmit application' : 'Save & continue',
            isLoading: _busy,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

class _DocumentsSection extends ConsumerStatefulWidget {
  const _DocumentsSection({
    required this.organizer,
    required this.userId,
    required this.canUpload,
  });

  final OrganizerProfile organizer;
  final String userId;
  final bool canUpload;

  @override
  ConsumerState<_DocumentsSection> createState() => _DocumentsSectionState();
}

class _DocumentsSectionState extends ConsumerState<_DocumentsSection> {
  String? _uploading;

  Future<void> _upload(String docType) async {
    final picker = ref.read(documentPickerProvider);
    final repo = ref.read(profileRepositoryProvider);
    try {
      final picked = await picker.pick();
      if (picked == null) return;
      if (picked.bytes.length > _maxUploadBytes) {
        if (mounted) SanchariToast.error(context, 'File is larger than 5 MB.');
        return;
      }
      setState(() => _uploading = docType);
      await repo.uploadKycDocument(
        userId: widget.userId,
        organizerId: widget.organizer.id,
        docType: docType,
        fileName: picked.name,
        bytes: picked.bytes,
        contentType: picked.contentType,
      );
      ref.invalidate(organizerDocumentsProvider(widget.organizer.id));
      if (mounted) SanchariToast.success(context, 'Document uploaded.');
    } on SanchariFailure catch (e) {
      if (mounted) SanchariToast.error(context, e.message);
    } catch (_) {
      if (mounted) SanchariToast.error(context, 'Could not read that file. Try another one.');
    } finally {
      if (mounted) setState(() => _uploading = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final docs = ref.watch(organizerDocumentsProvider(widget.organizer.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text('KYC documents', style: Theme.of(context).textTheme.titleMedium),
        Text('PDF, JPG or PNG up to 5 MB.', style: Theme.of(context).textTheme.bodySmall),
        docs.when(
          loading: () => const SanchariShimmerSkeleton.list(count: 2),
          error: (e, _) => SanchariErrorState(
            message: SanchariFailure.from(e).message,
            onRetry: () => ref.invalidate(organizerDocumentsProvider(widget.organizer.id)),
          ),
          data: (list) => Column(
            spacing: AppSpacing.sm,
            children: [
              for (final entry in _docLabels.entries)
                _DocRow(
                  label: entry.value,
                  latest: list.where((d) => d.docType == entry.key).firstOrNull,
                  busy: _uploading == entry.key,
                  canUpload: widget.canUpload && _uploading == null,
                  onUpload: () => _upload(entry.key),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DocRow extends StatelessWidget {
  const _DocRow({
    required this.label,
    required this.latest,
    required this.busy,
    required this.canUpload,
    required this.onUpload,
  });

  final String label;
  final OrganizerDocument? latest;
  final bool busy;
  final bool canUpload;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    final doc = latest;
    final note = doc?.reviewNote;
    return SanchariSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(child: Text(label, style: Theme.of(context).textTheme.labelLarge)),
              SanchariStatusBadge(doc == null ? 'not uploaded' : doc.status),
            ],
          ),
          if (note != null && note.trim().isNotEmpty) Text('Reviewer note: $note'),
          if (canUpload || busy)
            SanchariSecondaryButton(
              label: doc == null ? 'Upload' : 'Replace',
              icon: Icons.upload_file,
              isLoading: busy,
              onPressed: canUpload ? onUpload : null,
            ),
        ],
      ),
    );
  }
}
