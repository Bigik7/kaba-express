export type EmploymentType = 'employee' | 'freelance';
export type AfterDropoffMode = 'return_home' | 'take_in_dropoff_zone';
export type PolicyAudience = 'employee' | 'freelance' | 'all';

export interface InterZonePolicy {
  afterDropoffMode: AfterDropoffMode;
  maxJobsOutside: number | null;
  maxMinutesOutside: number | null;
  appliesTo: PolicyAudience;
}

/**
 * RG-17 — un livreur peut-il prendre une course dans la zone de dépôt ?
 * Les salariés reviennent par défaut vers leur zone d'attache.
 * Les freelances peuvent enchaîner N courses / T minutes.
 */
export function canTakeJobInDropoffZone(
  policy: InterZonePolicy,
  employmentType: EmploymentType,
  jobsAlreadyTaken: number,
  minutesOutside: number,
): boolean {
  if (policy.appliesTo !== 'all' && policy.appliesTo !== employmentType) {
    return false;
  }
  if (policy.afterDropoffMode === 'return_home') {
    return false;
  }
  if (policy.maxJobsOutside != null && jobsAlreadyTaken >= policy.maxJobsOutside) {
    return false;
  }
  if (policy.maxMinutesOutside != null && minutesOutside >= policy.maxMinutesOutside) {
    return false;
  }
  return true;
}

/** Politique de départ (hypothèse 10 du cahier des charges). */
export function defaultPolicyFor(employmentType: EmploymentType): InterZonePolicy {
  if (employmentType === 'employee') {
    return {
      afterDropoffMode: 'return_home',
      maxJobsOutside: null,
      maxMinutesOutside: null,
      appliesTo: 'employee',
    };
  }
  return {
    afterDropoffMode: 'take_in_dropoff_zone',
    maxJobsOutside: 2,
    maxMinutesOutside: 45,
    appliesTo: 'freelance',
  };
}
