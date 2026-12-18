import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../../router/routes.dart';
import '../../widgets/async_states.dart';

class TravelerProfileScreen extends ConsumerWidget {
  const TravelerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider);
    final organizer = ref.watch(currentOrganizerProfileProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: Column(
          children: [
            SanchariOfflineBanner(
              isOffline: profile.hasError && SanchariFailure.from(profile.error!).isOffline,
            ),
            Expanded(
              child: profile.when(
                loading: () => const ContentColumn(
                  maxWidth: 560,
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: SanchariShimmerSkeleton.profile(),
                  ),
                ),
                error: (e, _) => SanchariErrorState(
                  message: SanchariFailure.from(e).message,
                  onRetry: () => ref.invalidate(currentUserProfileProvider),
                ),
                data: (p) => p == null
                    ? SanchariEmptyState(
                        icon: Icons.person_outline,
                        title: 'Profile not found',
                        subtitle: 'We could not load your profile.',
                        actionLabel: 'Retry',
                        onAction: () => ref.invalidate(currentUserProfileProvider),
                      )
                    : _ProfileBody(profile: p, organizer: organizer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileBody extends ConsumerStatefulWidget {
  const _ProfileBody({required this.profile, required this.organizer});

  final UserProfile profile;
  final OrganizerProfile? organizer;

  @override
  ConsumerState<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends ConsumerState<_ProfileBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.profile.fullName ?? '');
  late final TextEditingController _phone =
      TextEditingController(text: widget.profile.phone ?? '');
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(profileRepositoryProvider).updateProfile(
            userId: widget.profile.id,
            fullName: _name.text,
            phone: _phone.text,
          );
      if (!mounted) return;
      SanchariToast.success(context, 'Profile updated.');
    } on SanchariFailure catch (e) {
      if (mounted) SanchariToast.error(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logout() async {
    final ok = await SanchariConfirmDialog.show(
      context,
      title: 'Log out?',
      message: 'You will need to sign in again to book trips.',
      confirmLabel: 'Log out',
    );
    if (!ok) return;
    try {
      await ref.read(authRepositoryProvider).signOut();
    } on SanchariFailure catch (e) {
      if (mounted) SanchariToast.error(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = widget.profile;
    final display = (p.fullName?.trim().isNotEmpty ?? false) ? p.fullName!.trim() : 'Traveler';
    final organizerTile = _organizerEntry(p, widget.organizer);

    final dark = theme.brightness == Brightness.dark;
    final sections = <Widget>[
      Semantics(
        container: true,
        label: 'Signed in as $display${p.email == null ? '' : ', ${p.email}'}',
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: dark ? AppColors.surfaceDark : AppColors.primary,
            border: dark ? Border.all(color: AppColors.borderDark) : null,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.secondary,
                  child: Text(display[0].toUpperCase(),
                      style: theme.textTheme.headlineSmall?.copyWith(color: AppColors.primary)),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: [
                    Text(display,
                        style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    if (p.email != null)
                      Text(p.email!,
                          style: const TextStyle(color: Colors.white70),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: SanchariStatusBadge(p.isActive ? 'verified' : p.status),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: Text('Personal details', style: theme.textTheme.titleMedium),
      ),
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Form(
          key: _formKey,
          child: Column(
            spacing: AppSpacing.md,
            children: [
              SanchariTextField(label: 'Full name', controller: _name, validator: Validators.fullName),
              SanchariTextField(
                label: 'Phone',
                controller: _phone,
                keyboardType: TextInputType.phone,
                validator: Validators.optionalPhone,
              ),
              SizedBox(
                width: double.infinity,
                child: SanchariPrimaryButton(label: 'Save changes', isLoading: _busy, onPressed: _save),
              ),
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
        child: Text('Account', style: theme.textTheme.titleMedium),
      ),
      organizerTile,
      const SizedBox(height: AppSpacing.sm),
      SanchariSurfaceCard(
        onTap: () => context.push(Routes.settings),
        child: const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.settings_outlined),
          title: Text('Account settings'),
          trailing: Icon(Icons.chevron_right),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      SanchariSecondaryButton(label: 'Log out', icon: Icons.logout, onPressed: _logout),
    ];

    return ContentColumn(
      maxWidth: 560,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.md),
        children: SanchariFadeSlideIn.stagger(sections),
      ),
    );
  }

  Widget _organizerEntry(UserProfile p, OrganizerProfile? organizer) {
    if (p.isOrganizer) {
      return SanchariSurfaceCard(
        onTap: () => context.go(Routes.organizer),
        child: const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.business_center_outlined),
          title: Text('Organizer Portal'),
          subtitle: Text('Manage your trips and bookings'),
          trailing: Icon(Icons.chevron_right),
        ),
      );
    }
    return SanchariSurfaceCard(
      onTap: () => context.push(Routes.becomeOrganizer),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.storefront_outlined),
        title: Text(organizer == null ? 'Become an Organizer' : 'Organizer application'),
        subtitle: Text(organizer == null
            ? 'Host trips on Sanchari after a quick KYC'
            : 'Status: ${organizer.verificationStatus}'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
