/** Timeline units are milliseconds relative to the shared presentation epoch. */
export interface ParodyAssetRule {
  sourceTerm: string
  parodyName: string
  meshVariantId: string
  paletteOverride: [string, string, string]
  disclaimerTag: 'PARODY_SAFE'
}

export interface BeatAction {
  startMs: number
  durationMs: number
  clause: string
  rigMorphs: Array<{
    bone: string
    scale: [number, number, number]
    blendshape?: string
  }>
  /** Applied visual, overlay, semantic tag. Reversals can borrow a previous visual. */
  vfxPresets: [string, string, string]
  reverse: boolean
  impactFrames: 0 | 1 | 2 | 3
  hitstopMs: number
  cutawayScene?: 'LIVING_ROOM_TIMELAPSE' | 'NEWS_BROADCAST' | null
  cutMs: number
  audioBedOverride?: string
}

export interface BarAnimationSpec {
  barId: string
  speakerId: string
  targetId: string
  text: string
  barType: 'punchline' | 'entendre' | 'scheme' | 'nameflip' | 'metaphor' | 'personal' | 'rebuttal' | 'haymaker'
  intensityTier: 1 | 2 | 3 | 4 | 5
  parodySafeMode: true
  durationMs: number
  beats: BeatAction[]
  parodyMappings: ParodyAssetRule[]
  cameraTrack: Array<{ tMs: number, fov: number, shakeAmp: number, dutchDeg: number }>
  audioCues: Array<{
    tMs: number
    bus: 'BED' | 'TRANSIENT'
    sfxId: string
    preLapMs: number
  }>
}
